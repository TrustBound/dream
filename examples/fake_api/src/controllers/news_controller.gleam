//// The news of the app, from the feeds of the news service in services.

import dream/context.{type EmptyContext}
import dream/http/api.{type Request, type Response}
import dream/http/response.{create_json_response, create_stream_response}
import dream/http/status.{ok}
import gleam/int
import gleam/json.{array, object, string}
import news_service.{
  type Headline, type NewsError, NoAnswerInTime, ServiceFailed, get_headlines,
  get_live_stream,
}
import services.{type Services}

const bad_gateway = 502

const gateway_timeout = 504

/// GET /headlines: the headlines as JSON.
///
/// ```gleam
/// import controllers/news_controller.{headlines}
///
/// pub fn handle_request(request, context, services) {
///   headlines(request, context, services)
/// }
/// ```
pub fn headlines(
  _request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case get_headlines(services.headlines) {
    Ok(headlines) -> create_json_response(ok, format_headlines_json(headlines))
    Error(error) -> error_response(error)
  }
}

/// GET /live: the live feed, streamed from the service to the client
/// line by line.
///
/// ```gleam
/// import controllers/news_controller.{live}
///
/// pub fn handle_request(request, context, services) {
///   live(request, context, services)
/// }
/// ```
pub fn live(
  _request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case get_live_stream(services.live) {
    Ok(lines) -> create_stream_response(ok, lines, "application/x-ndjson")
    Error(error) -> error_response(error)
  }
}

/// The answer to each error of the news service.
fn error_response(error: NewsError) -> Response {
  case error {
    NoAnswerInTime(timeout_ms:) ->
      create_json_response(
        gateway_timeout,
        format_error_json(
          "The news service did not answer in "
          <> int.to_string(timeout_ms)
          <> " ms",
        ),
      )
    ServiceFailed(reason:) ->
      create_json_response(
        bad_gateway,
        format_error_json("The news service failed: " <> reason),
      )
  }
}

fn format_headlines_json(headlines: List(Headline)) -> String {
  object([
    #(
      "headlines",
      array(headlines, fn(headline) {
        object([
          #("title", string(headline.title)),
          #("url", string(headline.url)),
        ])
      }),
    ),
  ])
  |> json.to_string
}

fn format_error_json(message: String) -> String {
  object([#("error", string(message))]) |> json.to_string
}
