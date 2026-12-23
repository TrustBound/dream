//// Response conversion from Dream to Mist format
////
//// The reference [Dream vs Mist](https://github.com/TrustBound/dream/blob/3.0.0/docs/reference/dream-vs-mist.md) shows what this conversion does for you.
////
//// This module provides functions to convert Dream HTTP responses
//// to Mist response format, including status code, header, and cookie conversion.
////
//// This is an internal module used by the Dream server implementation.
//// Most applications won't need to use this directly.

import dream/http/cookie.{type Cookie, type SameSite, Cookie, Lax, None, Strict}
import dream/http/header.{
  type Header, get_header_name, get_header_value, remove_header,
}
import dream/http/response.{
  type Response, Bytes as DreamBytes, File, Stream, Text, Upgrade,
  create_text_response,
}
import dream/servers/mist/upgrade.{type Upgrade}
import gleam/bytes_tree.{from_bit_array, from_string}
import gleam/erlang/process.{type Subject, new_subject, receive, send}
import gleam/http/request.{type Request}
import gleam/http/response.{new, prepend_header, set_body, set_header} as http_response
import gleam/int.{to_string}
import gleam/io.{println_error}
import gleam/list.{fold, key_set, map}
import gleam/option.{type Option, Some}
import gleam/string.{inspect, lowercase, pad_start, slice}
import gleam/time/calendar.{type Month, month_to_int, utc_offset}
import gleam/time/timestamp.{from_unix_seconds, to_calendar}
import gleam/yielder.{type Yielder, Done, Next, step}
import mist.{
  type ChunkNext, type Connection, type ResponseData, Bytes as MistBytes,
  ChunkContinue, ChunkStop, chunk_stop_abnormal, chunked, send_chunk, send_file,
}

import simplifile.{file_info}

// Both TLS and HTTP/2 can read the entire length of a Mist file at once.
// Never hand them more than a single bounded transfer.
const direct_file_limit = 262_144

/// Matches the initialisation timeout mist gives the chunk actor
const chunk_actor_start_timeout_ms = 1000

type DrainMessage {
  DrainNext
}

type DrainState {
  DrainState(remaining: Yielder(BitArray), subject: Subject(DrainMessage))
}

const seconds_per_day = 86_400

/// The day names in order from Thursday, the day of 1 January 1970.
const day_names_from_thursday = "ThuFriSatSunMonTueWed"

/// The month names in order from January.
const month_names_from_january = "JanFebMarAprMayJunJulAugSepOctNovDec"

/// Convert Dream response to Mist response format
///
/// Converts a Dream HTTP response to Mist's response format.
/// This includes converting:
///
/// - Status code (Int remains Int)
/// - Headers (Dream Header to Mist tuple format)
/// - Cookies (each cookie becomes its own `Set-Cookie` header per RFC 6265)
/// - Body (Text, Bytes or Stream to Mist ResponseData)
///
/// The adapter dispatches each body after middleware returns:
/// - `Text`: Converted to bytes and sent immediately
/// - `Bytes`: Sent as-is
/// - `File`: Sent from disk, with bounded reads for large files
/// - `Upgrade`: Run only for a successful upgrade response
/// - `Stream`: Sent with chunked transfer encoding on the connection of
///   `mist_request`
///
/// ## Parameters
///
/// - `mist_request`: The Mist request that the response answers. A `Stream`
///   body uses its connection.
/// - `dream_response`: Dream Response with all fields populated
///
/// ## Returns
///
/// Mist HTTP response ready to send to the client
///
/// ## Example
///
/// ### Convert a response <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_response_convert.gleam#L9-L18"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn send_user(
///   mist_request: Request(Connection),
///   user_json: String,
/// ) -> http_response.Response(ResponseData) {
///   // Internal use - normally called by the request handler
///   let dream_response = create_json_response(200, user_json)
///   let mist_response = convert(mist_request, dream_response)
///   // Mist server sends mist_response to client
///   mist_response
/// }
/// ```
pub fn convert(
  mist_request: Request(Connection),
  dream_response: Response,
) -> http_response.Response(ResponseData) {
  case dream_response.body {
    Text(text) -> fixed_response(dream_response, MistBytes(from_string(text)))
    DreamBytes(bytes) ->
      fixed_response(dream_response, MistBytes(from_bit_array(bytes)))
    File(path) -> convert_file(mist_request, dream_response, path)
    Stream(stream) -> convert_stream(mist_request, dream_response, stream)
    Upgrade(switch) -> handle_upgrade(mist_request, dream_response, switch)
  }
}

fn fixed_response(
  dream_response: Response,
  response_data: ResponseData,
) -> http_response.Response(ResponseData) {
  new(dream_response.status)
  |> set_body(response_data)
  |> set_all_headers(build_response_headers(dream_response))
}

/// Send a Dream stream body as a Mist chunked response
///
/// Uses mist's actor-based chunked API to drain a Dream yielder,
/// sending each element as an HTTP chunk. Requires the original mist
/// request for connection access.
///
/// The chunk actor does not start draining until `mist.chunked` has
/// returned. On HTTP/1.1 mist hands the socket to the chunk actor only
/// after the actor has started; a stream that finishes before that
/// handoff makes the actor exit first, the handoff fails, and mist
/// answers the request with a 500 after the chunked body was already sent.
/// So the actor reports its subject back here, and the first `DrainNext`
/// is sent from the request process once `mist.chunked` is done.
fn convert_stream(
  mist_request: Request(Connection),
  dream_response: Response,
  stream: Yielder(BitArray),
) -> http_response.Response(ResponseData) {
  let headers = build_response_headers(dream_response)

  let base_response =
    http_response.Response(
      status: dream_response.status,
      headers: [],
      body: Nil,
    )
    |> set_all_headers(headers)

  let drain_subject = new_subject()

  let mist_response =
    chunked(
      request: mist_request,
      response: base_response,
      init: start_stream(drain_subject, stream, _),
      loop: drain_yielder_loop,
    )

  start_draining(drain_subject)

  mist_response
}

/// Send the first `DrainNext` to the chunk actor
///
/// The actor's `init` runs to completion before `mist.chunked` returns,
/// so its subject is already in this process's mailbox when the actor
/// started. When mist could not start the actor it has already returned
/// an error response, and there is nothing to drain.
fn start_draining(drain_subject: Subject(Subject(DrainMessage))) -> Nil {
  case receive(drain_subject, chunk_actor_start_timeout_ms) {
    Ok(subject) -> send(subject, DrainNext)
    Error(Nil) -> Nil
  }
}

fn convert_header_to_tuple(header: Header) -> #(String, String) {
  #(lowercase(get_header_name(header)), get_header_value(header))
}

fn add_cookie_header(
  headers: List(#(String, String)),
  cookie: Cookie,
) -> List(#(String, String)) {
  let cookie_header = format_cookie_header(cookie)
  [#("set-cookie", cookie_header), ..headers]
}

fn build_response_headers(dream_response: Response) -> List(#(String, String)) {
  let headers = map(dream_response.headers, convert_header_to_tuple)
  let headers_with_cookies =
    fold(dream_response.cookies, headers, add_cookie_header)
  case dream_response.content_type {
    Some(content_type) ->
      key_set(headers_with_cookies, "content-type", content_type)
    option.None -> headers_with_cookies
  }
}

fn add_header(
  mist_response: http_response.Response(body),
  header: #(String, String),
) -> http_response.Response(body) {
  case header.0 {
    "set-cookie" -> prepend_header(mist_response, header.0, header.1)
    _ -> set_header(mist_response, header.0, header.1)
  }
}

fn set_all_headers(
  mist_response: http_response.Response(body),
  headers: List(#(String, String)),
) -> http_response.Response(body) {
  fold(headers, mist_response, add_header)
}

fn drain_yielder_loop(
  state: DrainState,
  _message: DrainMessage,
  connection: Connection,
) -> ChunkNext(DrainState) {
  case step(state.remaining) {
    Next(chunk, rest) -> send_chunk_and_continue(state, chunk, rest, connection)
    Done -> ChunkStop
  }
}

fn send_chunk_and_continue(
  state: DrainState,
  chunk: BitArray,
  rest: Yielder(BitArray),
  connection: Connection,
) -> ChunkNext(DrainState) {
  case send_chunk(connection, chunk) {
    Ok(Nil) -> {
      send(state.subject, DrainNext)
      ChunkContinue(DrainState(remaining: rest, subject: state.subject))
    }
    Error(Nil) -> ChunkStop
  }
}

/// Format a cookie for the Set-Cookie header
fn format_cookie_header(cookie: Cookie) -> String {
  let Cookie(
    name,
    value,
    expires,
    max_age,
    domain,
    path,
    secure,
    http_only,
    same_site,
  ) = cookie

  let base = name <> "=" <> value

  base
  |> add_expiry(expires)
  |> add_max_age(max_age)
  |> add_cookie_attribute("Domain", domain)
  |> add_cookie_attribute("Path", path)
  |> add_cookie_flag("Secure", secure)
  |> add_cookie_flag("HttpOnly", http_only)
  |> format_same_site(same_site, _)
}

fn add_expiry(text: String, expires: Option(Int)) -> String {
  case expires {
    Some(expiry) -> text <> "; Expires=" <> format_http_date(expiry)
    option.None -> text
  }
}

fn add_max_age(text: String, age: Option(Int)) -> String {
  case age {
    Some(seconds) -> text <> "; Max-Age=" <> to_string(seconds)
    option.None -> text
  }
}

fn add_cookie_attribute(
  text: String,
  name: String,
  value: Option(String),
) -> String {
  case value {
    Some(attribute) -> text <> "; " <> name <> "=" <> attribute
    option.None -> text
  }
}

fn add_cookie_flag(text: String, flag: String, enabled: Bool) -> String {
  case enabled {
    True -> text <> "; " <> flag
    False -> text
  }
}

/// Writes a time as an HTTP date in the IMF-fixdate form of RFC 9110
/// section 5.6.7, which RFC 6265 section 4.1.1 requires for `Expires`, for
/// example `Tue, 14 Nov 2023 22:13:20 GMT`. The time is in seconds since the
/// Unix epoch and is written in UTC.
fn format_http_date(seconds_since_epoch: Int) -> String {
  let #(date, time) =
    from_unix_seconds(seconds_since_epoch)
    |> to_calendar(utc_offset)
  get_day_name(seconds_since_epoch)
  <> ", "
  <> format_number(date.day, 2)
  <> " "
  <> get_month_name(date.month)
  <> " "
  <> format_number(date.year, 4)
  <> " "
  <> format_number(time.hours, 2)
  <> ":"
  <> format_number(time.minutes, 2)
  <> ":"
  <> format_number(time.seconds, 2)
  <> " GMT"
}

/// The day of the week, from the whole days since the epoch. The remainders
/// are made non-negative, so a time before the epoch gets the correct day.
fn get_day_name(seconds_since_epoch: Int) -> String {
  let seconds_into_day =
    { seconds_since_epoch % seconds_per_day + seconds_per_day }
    % seconds_per_day
  let days_since_epoch =
    { seconds_since_epoch - seconds_into_day } / seconds_per_day
  let day_of_week = { days_since_epoch % 7 + 7 } % 7
  slice(day_names_from_thursday, day_of_week * 3, 3)
}

fn get_month_name(month: Month) -> String {
  let month_index = month_to_int(month) - 1
  slice(month_names_from_january, month_index * 3, 3)
}

/// Writes `number` in decimal with zeros in front, to at least `width`
/// digits.
fn format_number(number: Int, width: Int) -> String {
  pad_start(to_string(number), to: width, with: "0")
}

/// An error status from middleware must never open a streaming connection.
fn handle_upgrade(
  request: Request(Connection),
  response: Response,
  switch: Upgrade,
) -> http_response.Response(ResponseData) {
  case response.status {
    200 -> switch(request, build_response_headers(response))
    _ -> fixed_response(response, MistBytes(from_string("")))
  }
}

fn start_stream(
  drain_subject: Subject(Subject(DrainMessage)),
  stream: Yielder(BitArray),
  subject: Subject(DrainMessage),
) -> DrainState {
  send(drain_subject, subject)
  DrainState(remaining: stream, subject: subject)
}

fn format_same_site(
  same_site: Option(SameSite),
  with_http_only: String,
) -> String {
  case same_site {
    Some(Strict) -> with_http_only <> "; SameSite=Strict"
    Some(Lax) -> with_http_only <> "; SameSite=Lax"
    Some(None) -> with_http_only <> "; SameSite=None"
    option.None -> with_http_only
  }
}

fn convert_file(request, response: Response, path) {
  // The transport controls framing. A stale length or transfer coding in
  // a response from middleware must never be sent with the new body.
  let headers =
    response.headers
    |> remove_header("Content-Length")
    |> remove_header("Transfer-Encoding")
  let clean = response.Response(..response, headers: headers)
  send_file_response(request, clean, path)
}

fn send_file_response(request, clean, path) {
  case file_info(path) {
    Ok(info) if info.size > direct_file_limit ->
      start_file_stream(request, clean, path)
    Ok(info) if info.size == 0 ->
      fixed_response(clean, MistBytes(from_string("")))
    Ok(_) -> convert_small_file(path, clean)
    Error(reason) -> missing_file_response(inspect(reason))
  }
}

fn convert_small_file(path, response) {
  case send_file(path, offset: 0, limit: Some(direct_file_limit)) {
    Ok(data) -> fixed_response(response, data)
    Error(reason) -> missing_file_response(inspect(reason))
  }
}

fn missing_file_response(reason) {
  // Do not disclose private paths or distinguish a denied path from a missing one.
  let message = "Not found"
  println_error("File response failed: " <> reason)
  fixed_response(
    create_text_response(404, message),
    MistBytes(from_string(message)),
  )
}

fn start_file_stream(request, response: Response, path) {
  let ready = new_subject()
  let headers = build_response_headers(response)
  let base = new(response.status) |> set_all_headers(headers)
  let result =
    chunked(
      request: request,
      response: base,
      init: fn(subject) { init_file_transfer(path, subject, ready) },
      loop: handle_file_transfer,
    )
  start_draining(ready)
  result
}

fn init_file_transfer(path, subject, ready) {
  send(ready, subject)
  path
}

fn handle_file_transfer(path, _message: DrainMessage, connection) {
  case run_file_transfer(path, send_chunk(connection, _)) {
    Ok(Nil) -> ChunkStop
    Error(reason) -> chunk_stop_abnormal(reason)
  }
}

@external(erlang, "dream_file_ffi", "run_file_transfer")
fn run_file_transfer(
  path: String,
  write: fn(BitArray) -> Result(Nil, Nil),
) -> Result(Nil, String)
