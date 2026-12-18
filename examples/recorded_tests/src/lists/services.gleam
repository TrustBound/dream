//// The services of the lists app: the connection to PostgreSQL.

import dream_postgres/error.{describe_error}
import dream_postgres/pool.{type Connection, start_pool}
import dream_postgres/url.{parse_database_url}
import envoy
import gleam/result

pub type Services {
  Services(database: Connection)
}

/// The services of the running app: a pool of connections to the
/// database at `DATABASE_URL`.
pub fn initialize_services() -> Result(Services, String) {
  use url <- result.try(
    envoy.get("DATABASE_URL")
    |> result.replace_error("Set DATABASE_URL to the URL of the database"),
  )
  use database <- result.try(
    parse_database_url(url)
    |> result.try(start_pool)
    |> result.map_error(describe_error),
  )
  Ok(Services(database:))
}
