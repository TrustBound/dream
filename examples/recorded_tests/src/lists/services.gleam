//// The services of the lists app: the connection to PostgreSQL.

import dream_postgres/error.{format_error}
import dream_postgres/pool.{type Connection, start_pool}
import dream_postgres/url.{parse_database_url}
import envoy.{get}
import gleam/result.{map_error, replace_error, try}

/// The request handlers share the list database.
pub type Services {
  /// Provide the list database to the controllers.
  Services(database: Connection)
}

/// The services of the running app: a pool of connections to the
/// database at `DATABASE_URL`.
///
/// ```gleam
/// import lists/services.{initialize_services}
///
/// pub fn configure_application() {
///   initialize_services()
/// }
/// ```
pub fn initialize_services() -> Result(Services, String) {
  use url <- try(
    get("DATABASE_URL")
    |> replace_error("Set DATABASE_URL to the URL of the database"),
  )
  use database <- try(
    parse_database_url(url)
    |> try(start_pool)
    |> map_error(format_error),
  )
  Ok(Services(database:))
}
