//// The client of the news service. Each feed of the service has its own
//// URL, so each function takes the request of one feed as its first
//// parameter, and returns a `NewsError` that says what went wrong.

import dream_http_client/client.{
  type ClientRequest, type SendError, type StreamFailure, type TransportError,
  HttpFailure, RequestError, ResponseError, TimedOut, TransportFailure,
  add_header, connect_timeout, new, send, stream_failure_to_string,
  stream_yielder, timeout, transport_error_to_string,
}
import gleam/bytes_tree.{type BytesTree, to_bit_array}
import gleam/dynamic/decode.{type Decoder, at, field, success}
import gleam/http.{type Scheme}
import gleam/int.{to_string}
import gleam/json.{
  UnableToDecode, UnexpectedByte, UnexpectedEndOfInput, UnexpectedSequence,
  parse_bits,
}
import gleam/list
import gleam/result.{map_error, try}
import gleam/string.{join}
import gleam/yielder.{type Yielder, Done, Next, append, empty, single, step}

/// A news item returned in the feed.
pub type Headline {
  /// Build a headline from its decoded fields.
  Headline(title: String, url: String)
}

/// Why the upstream news feed could not supply headlines.
pub type NewsError {
  /// The service did not answer in time.
  NoAnswerInTime(timeout_ms: Int)
  /// Any other failure: an error status, no connection, a body that is
  /// not the JSON we expect.
  ServiceFailed(reason: String)
}

/// The request of one feed of the news service. Each call waits at most
/// 1 second for a connection, and at most 2 seconds for the answer.
///
/// ```gleam
/// import news_service.{feed_request}
///
/// pub fn preview(scheme) {
///   feed_request(scheme, "localhost", 3000, "/health")
/// }
/// ```
pub fn feed_request(
  scheme: Scheme,
  host: String,
  port: Int,
  path: String,
) -> ClientRequest {
  new()
  |> client.scheme(scheme)
  |> client.host(host)
  |> client.port(port)
  |> client.path(path)
  |> connect_timeout(1000)
  |> timeout(2000)
  |> add_header("accept", "application/json")
}

/// The headlines of the feed, from `{"headlines": [{"title", "url"}]}`.
///
/// ```gleam
/// import news_service.{get_headlines}
///
/// pub fn load_example(feed) {
///   get_headlines(feed)
/// }
/// ```
pub fn get_headlines(feed: ClientRequest) -> Result(List(Headline), NewsError) {
  use response <- try(send(feed) |> map_error(send_error_to_news_error))
  parse_bits(response.body, headlines_decoder())
  |> map_error(fn(error) {
    ServiceFailed("The body is not a list of headlines: " <> describe(error))
  })
}

/// The live feed, line by line as the service sends it. The first chunk
/// tells if the service answered, so an error status or a timeout is an
/// `Error` here, before the status of our own response goes out.
///
/// ```gleam
/// import news_service.{get_live_stream}
///
/// pub fn load_example(feed) {
///   get_live_stream(feed)
/// }
/// ```
pub fn get_live_stream(
  feed: ClientRequest,
) -> Result(Yielder(BitArray), NewsError) {
  case step(stream_yielder(feed)) {
    Next(Ok(first), rest) ->
      Ok(
        single(Ok(first))
        |> append(rest)
        |> yielder.map(format_chunk_or_failure_line),
      )
    Next(Error(failure), _rest) -> Error(stream_failure_to_news_error(failure))
    Done -> Ok(empty())
  }
}

// After the first chunk, our status is already sent. A failure can only
// end the stream with a line that says what went wrong.
fn format_chunk_or_failure_line(
  chunk: Result(BytesTree, StreamFailure),
) -> BitArray {
  case chunk {
    Ok(bytes) -> to_bit_array(bytes)
    Error(failure) -> <<
      "The news service failed: ":utf8,
      stream_failure_to_string(failure):utf8,
      "\n":utf8,
    >>
  }
}

fn send_error_to_news_error(error: SendError) -> NewsError {
  case error {
    ResponseError(response:) -> status_to_news_error(response.status)
    RequestError(error:) -> transport_error_to_news_error(error)
  }
}

fn stream_failure_to_news_error(failure: StreamFailure) -> NewsError {
  case failure {
    HttpFailure(response:) -> status_to_news_error(response.status)
    TransportFailure(error:) -> transport_error_to_news_error(error)
  }
}

fn status_to_news_error(status: Int) -> NewsError {
  ServiceFailed("HTTP " <> to_string(status))
}

fn transport_error_to_news_error(error: TransportError) -> NewsError {
  case error {
    TimedOut(timeout_ms:) -> NoAnswerInTime(timeout_ms)
    _ -> ServiceFailed(transport_error_to_string(error))
  }
}

fn describe(error: json.DecodeError) -> String {
  case error {
    UnableToDecode(errors) ->
      errors |> list.map(format_decode_error) |> join("; ")
    UnexpectedEndOfInput -> "the JSON ends too soon"
    UnexpectedByte(byte) -> "the JSON has the byte " <> byte
    UnexpectedSequence(sequence) -> "the JSON has " <> sequence
  }
}

fn format_decode_error(error: decode.DecodeError) -> String {
  "expected "
  <> error.expected
  <> " at "
  <> join(error.path, ".")
  <> ", found "
  <> error.found
}

fn headlines_decoder() -> Decoder(List(Headline)) {
  at(["headlines"], decode.list(headline_decoder()))
}

fn headline_decoder() -> Decoder(Headline) {
  use title <- field("title", decode.string)
  use url <- field("url", decode.string)
  success(Headline(title:, url:))
}
