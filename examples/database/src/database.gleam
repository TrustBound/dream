//// Database Initialization
////
//// Sets up the PostgreSQL connection pool.
//// Note: Database migrations should be run separately (e.g., via `make migrate`)
//// before starting the application to avoid race conditions with multiple instances.

import dream_postgres/config.{
  TlsOff, database, default_config, host, password, port, set_pool_size, tls,
  user,
}
import dream_postgres/error.{format_error}
import dream_postgres/pool.{type Connection, start_pool}
import gleam/result.{map, map_error}

/// The connection shared by queries in this application.
pub type DatabaseService {
  /// Build a service from a live connection.
  DatabaseService(connection: Connection)
}

/// Open the PostgreSQL connection pool used by the application.
///
/// ```gleam
/// import database.{init_database}
///
/// pub fn preview() {
///   init_database()
/// }
/// ```
pub fn init_database() -> Result(DatabaseService, String) {
  default_config()
  |> host("localhost")
  |> port(5435)
  |> database("dream_example_database_db")
  |> user("postgres")
  |> password("postgres")
  |> set_pool_size(10)
  // The local database of docker-compose.yml has no TLS
  |> tls(TlsOff)
  |> start_pool
  |> map(DatabaseService)
  |> map_error(format_error)
}
