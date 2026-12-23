//// The services of the app: what each controller needs from outside.

import dream_http_client/client.{type ClientRequest}
import forecast_service.{base_request}
import gleam/http.{Https}

/// The request handlers share the configured forecast client.
pub type Services {
  /// Provide the configured forecast client to the controllers.
  Services(forecasts: ClientRequest)
}

/// The services of the running app: the forecast service at its real
/// address. The app builds the base request one time, at start.
///
/// ```gleam
/// import services.{initialize_services}
///
/// pub fn configure_application() {
///   initialize_services()
/// }
/// ```
pub fn initialize_services() -> Services {
  Services(forecasts: base_request(Https, "forecasts.example.com", 443))
}
