//// The client of the forecast service. Each function takes the base
//// request of the service as its first parameter, and returns a
//// `ForecastError` that says what went wrong.

import dream_http_client/client.{
  type ClientRequest, type SendError, type StreamFailure, type TransportError,
  HttpFailure, RequestError, ResponseError, TimedOut, TransportFailure,
  add_header, connect_timeout, method, new, path, send, stream_failure_to_string,
  stream_yielder, timeout, transport_error_to_string,
}
import gleam/bytes_tree.{type BytesTree, to_bit_array}
import gleam/dynamic/decode.{type Decoder, field, success}
import gleam/http.{type Scheme, Post}
import gleam/int
import gleam/json.{
  UnableToDecode, UnexpectedByte, UnexpectedEndOfInput, UnexpectedSequence,
  object, parse_bits,
}
import gleam/list
import gleam/result.{map_error, try}
import gleam/string.{join}
import gleam/yielder.{type Yielder, Done, Next, append, empty, single, step}

/// The weather reported by the service for a city.
pub type Forecast {
  /// Build a forecast from its decoded fields.
  Forecast(city: String, high: Int, low: Int)
}

/// The subscription returned when a city watch is created.
pub type Watch {
  /// Build a watch from its decoded fields.
  Watch(id: String, city: String)
}

/// An upstream request or response that prevented a forecast.
pub type ForecastError {
  /// The service does not know the city: it answered 404.
  UnknownCity(city: String)
  /// The service did not answer in time.
  NoAnswerInTime(timeout_ms: Int)
  /// Any other failure: a status of 500, no connection, a body that is
  /// not the JSON we expect.
  ServiceFailed(reason: String)
}

/// The base request of the forecast service. Each call waits at most 1
/// second for a connection, and at most 2 seconds for the answer.
///
/// ```gleam
/// import forecast_service.{base_request}
///
/// pub fn preview(scheme) {
///   base_request(scheme, "localhost", 3000)
/// }
/// ```
pub fn base_request(scheme: Scheme, host: String, port: Int) -> ClientRequest {
  new()
  |> client.scheme(scheme)
  |> client.host(host)
  |> client.port(port)
  |> connect_timeout(1000)
  |> timeout(2000)
  |> add_header("accept", "application/json")
}

/// The forecast of `city`, from `GET /v1/forecasts/<city>`.
///
/// ```gleam
/// import forecast_service.{get_forecast}
///
/// pub fn load_example(service) {
///   get_forecast(service, "London")
/// }
/// ```
pub fn get_forecast(
  service: ClientRequest,
  city: String,
) -> Result(Forecast, ForecastError) {
  use response <- try(
    service
    |> path("/v1/forecasts/" <> city)
    |> send()
    |> map_error(send_error_to_forecast_error(_, city)),
  )
  parse_body(response.body, forecast_decoder())
}

/// Asks the service to watch `city`, with `POST /v1/watches` and the
/// JSON `{"city": city}`.
///
/// ```gleam
/// import forecast_service.{get_city_updates}
///
/// pub fn load_example(service) {
///   get_city_updates(service, "London")
/// }
/// ```
pub fn get_city_updates(
  service: ClientRequest,
  city: String,
) -> Result(Watch, ForecastError) {
  let body = object([#("city", json.string(city))]) |> json.to_string
  use response <- try(
    service
    |> method(Post)
    |> path("/v1/watches")
    |> add_header("content-type", "application/json")
    |> client.body(body)
    |> send()
    |> map_error(send_error_to_forecast_error(_, city)),
  )
  parse_body(response.body, watch_decoder())
}

/// The hourly forecast of `city`, from `GET /v1/forecasts/<city>/hourly`,
/// chunk by chunk as the service sends it. The first chunk tells if the
/// service answered, so a 404 or a timeout is an `Error` here, before the
/// status of our own response goes out.
///
/// ```gleam
/// import forecast_service.{get_hourly_stream}
///
/// pub fn load_example(service) {
///   get_hourly_stream(service, "London")
/// }
/// ```
pub fn get_hourly_stream(
  service: ClientRequest,
  city: String,
) -> Result(Yielder(BitArray), ForecastError) {
  let chunks =
    service
    |> path("/v1/forecasts/" <> city <> "/hourly")
    |> stream_yielder()
  get_forecast_stream(chunks, city)
}

// After the first chunk, our status is already sent. A failure can only
// end the stream with a line that says what went wrong.
fn format_chunk_or_failure_line(
  chunk: Result(BytesTree, StreamFailure),
) -> BitArray {
  case chunk {
    Ok(bytes) -> to_bit_array(bytes)
    Error(failure) -> <<
      "The forecast service failed: ":utf8,
      stream_failure_to_string(failure):utf8,
      "\n":utf8,
    >>
  }
}

fn send_error_to_forecast_error(
  error: SendError,
  city: String,
) -> ForecastError {
  case error {
    ResponseError(response:) -> status_to_forecast_error(response.status, city)
    RequestError(error:) -> transport_error_to_forecast_error(error)
  }
}

fn stream_failure_to_forecast_error(
  failure: StreamFailure,
  city: String,
) -> ForecastError {
  case failure {
    HttpFailure(response:) -> status_to_forecast_error(response.status, city)
    TransportFailure(error:) -> transport_error_to_forecast_error(error)
  }
}

fn status_to_forecast_error(status: Int, city: String) -> ForecastError {
  case status {
    404 -> UnknownCity(city)
    _ -> ServiceFailed("HTTP " <> int.to_string(status))
  }
}

fn transport_error_to_forecast_error(error: TransportError) -> ForecastError {
  case error {
    TimedOut(timeout_ms:) -> NoAnswerInTime(timeout_ms)
    _ -> ServiceFailed(transport_error_to_string(error))
  }
}

fn parse_body(body: BitArray, decoder: Decoder(a)) -> Result(a, ForecastError) {
  parse_bits(body, decoder)
  |> map_error(fn(error) { ServiceFailed(format_json_error(error)) })
}

fn format_json_error(error: json.DecodeError) -> String {
  case error {
    UnableToDecode(errors) ->
      errors |> list.map(format_decode_error) |> join("; ")
    UnexpectedEndOfInput -> "The JSON ends too soon"
    UnexpectedByte(byte) -> "The JSON has the byte " <> byte
    UnexpectedSequence(sequence) -> "The JSON has " <> sequence
  }
}

fn format_decode_error(error: decode.DecodeError) -> String {
  "Expected "
  <> error.expected
  <> " at "
  <> join(error.path, ".")
  <> ", found "
  <> error.found
}

fn forecast_decoder() -> Decoder(Forecast) {
  use city <- field("city", decode.string)
  use high <- field("high", decode.int)
  use low <- field("low", decode.int)
  success(Forecast(city:, high:, low:))
}

fn watch_decoder() -> Decoder(Watch) {
  use id <- field("id", decode.string)
  use city <- field("city", decode.string)
  success(Watch(id:, city:))
}

fn get_forecast_stream(chunks, city: String) {
  case step(chunks) {
    Next(Ok(first), rest) ->
      Ok(
        single(Ok(first))
        |> append(rest)
        |> yielder.map(format_chunk_or_failure_line),
      )
    Next(Error(failure), _rest) ->
      Error(stream_failure_to_forecast_error(failure, city))
    Done -> Ok(empty())
  }
}
