//// The services of the notes app: the note store, and the OpenSearch
//// client with the name of the index.

import dream_http_client/client.{host, new, port, scheme, timeout} as _
import dream_opensearch/client.{type Client, from_request}
import gleam/http.{Http}
import gleam/result.{map, map_error}
import gleam/string.{inspect}
import notes/store.{type Store, start, stop}

/// The request handlers share the notes store and its OpenSearch index.
pub type Services {
  /// Provide the notes store and its OpenSearch index to the controllers.
  Services(notes: Store, opensearch: Client, index: String)
}

/// The OpenSearch client of the running app. A search waits 2 seconds at
/// most: after that, the app answers 503 and does not keep the client
/// waiting for the 30 seconds of the default timeout.
///
/// ```gleam
/// import notes/services.{opensearch_client}
///
/// pub fn configure_application() {
///   opensearch_client()
/// }
/// ```
pub fn opensearch_client() -> Client {
  new()
  |> scheme(Http)
  |> host("localhost")
  |> port(9200)
  |> timeout(2000)
  |> from_request
}

/// Starts the note store, and gives the services with `opensearch` and the
/// name of the index
///
/// ```gleam
/// import notes/services.{start_services}
///
/// pub fn configure_application(opensearch) {
///   start_services("notes", opensearch)
/// }
/// ```
pub fn start_services(
  index: String,
  opensearch: Client,
) -> Result(Services, String) {
  start()
  |> map(fn(notes) { Services(notes:, opensearch:, index:) })
  |> map_error(inspect)
}

/// Stops the note store
///
/// ```gleam
/// import notes/services.{stop_services}
///
/// pub fn configure_application(services) {
///   stop_services(services)
/// }
/// ```
pub fn stop_services(services: Services) -> Nil {
  stop(services.notes)
}
