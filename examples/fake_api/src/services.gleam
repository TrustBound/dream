//// The services of the app: what each controller needs from outside.

import dream_http_client/client.{type ClientRequest}
import gleam/http.{Https}
import news_service.{feed_request}

/// The news service gives each feed as its own URL, so the app keeps one
/// request for each feed.
pub type Services {
  /// Provide the upstream news client to the controllers.
  Services(headlines: ClientRequest, live: ClientRequest)
}

/// The services of the running app: the feeds of the news service at
/// their real addresses. The app builds the requests one time, at start.
///
/// ```gleam
/// import services.{initialize_services}
///
/// pub fn configure_application() {
///   initialize_services()
/// }
/// ```
pub fn initialize_services() -> Services {
  Services(
    headlines: feed_request(Https, "news.example.com", 443, "/v2/headlines"),
    live: feed_request(Https, "news.example.com", 443, "/v2/live"),
  )
}
