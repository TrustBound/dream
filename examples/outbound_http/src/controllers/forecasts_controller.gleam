//// The forecasts of a city, from the forecast service in services.

import dream/context.{type EmptyContext}
import dream/http/api.{type Request, type Response, require_string}
import dream/http/error
import dream/http/response.{create_json_response, create_stream_response}
import dream/http/status.{created, not_found, ok}
import forecast_service.{
  type Forecast, type ForecastError, type Watch, NoAnswerInTime, ServiceFailed,
  UnknownCity, get_city_updates, get_forecast, get_hourly_stream,
}
import gleam/int
import gleam/json.{object, string}
import services.{type Services}

const bad_gateway = 502

const gateway_timeout = 504

/// GET /forecasts/:city: the forecast as JSON.
///
/// ```gleam
/// import controllers/forecasts_controller.{show}
///
/// pub fn handle_request(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  use city <- with_city(request)
  case get_forecast(services.forecasts, city) {
    Ok(forecast) -> create_json_response(ok, format_forecast_json(forecast))
    Error(error) -> error_response(error)
  }
}

/// POST /forecasts/:city/watches: asks the service to watch the city.
///
/// ```gleam
/// import controllers/forecasts_controller.{watch}
///
/// pub fn handle_request(request, context, services) {
///   watch(request, context, services)
/// }
/// ```
pub fn watch(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  use city <- with_city(request)
  case get_city_updates(services.forecasts, city) {
    Ok(watch) -> create_json_response(created, format_watch_json(watch))
    Error(error) -> error_response(error)
  }
}

/// GET /forecasts/:city/hourly: the hourly forecast, streamed from the
/// service to the client chunk by chunk.
///
/// ```gleam
/// import controllers/forecasts_controller.{hourly}
///
/// pub fn handle_request(request, context, services) {
///   hourly(request, context, services)
/// }
/// ```
pub fn hourly(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  use city <- with_city(request)
  case get_hourly_stream(services.forecasts, city) {
    Ok(lines) -> create_stream_response(ok, lines, "text/plain")
    Error(error) -> error_response(error)
  }
}

/// The answer to each error of the forecast service.
fn error_response(error: ForecastError) -> Response {
  case error {
    UnknownCity(city:) ->
      create_json_response(
        not_found,
        format_error_json("No forecast for " <> city),
      )
    NoAnswerInTime(timeout_ms:) ->
      create_json_response(
        gateway_timeout,
        format_error_json(
          "The forecast service did not answer in "
          <> int.to_string(timeout_ms)
          <> " ms",
        ),
      )
    ServiceFailed(reason:) ->
      create_json_response(
        bad_gateway,
        format_error_json("The forecast service failed: " <> reason),
      )
  }
}

fn with_city(request: Request, next: fn(String) -> Response) -> Response {
  case require_string(request, "city") {
    Ok(city) -> next(city)
    Error(problem) ->
      create_json_response(
        error.error_to_status_code(problem),
        format_error_json(error.get_error_message(problem)),
      )
  }
}

fn format_forecast_json(forecast: Forecast) -> String {
  object([
    #("city", string(forecast.city)),
    #("high", json.int(forecast.high)),
    #("low", json.int(forecast.low)),
  ])
  |> json.to_string
}

fn format_watch_json(watch: Watch) -> String {
  object([#("watch", string(watch.id))]) |> json.to_string
}

fn format_error_json(message: String) -> String {
  object([#("error", string(message))]) |> json.to_string
}
