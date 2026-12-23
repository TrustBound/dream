//// Open the PostgreSQL connection used by the task service.

import dream_postgres/config.{
  TlsOff, database, default_config, host, password, port, set_pool_size, tls,
  user,
}
import dream_postgres/pool.{type Connection, start_pool}
import gleam/io.{println}

/// Prepare the shared dependencies used by the tasks controllers.
///
/// ```gleam
/// import services/database.{initialize}
///
/// pub fn preview() {
///   initialize()
/// }
/// ```
pub fn initialize() -> Connection {
  println("Connecting to database...")

  let assert Ok(connection) =
    default_config()
    |> host("localhost")
    |> port(5437)
    |> database("tasks_db")
    |> user("postgres")
    |> password("postgres")
    |> set_pool_size(10)
    // The local database of docker-compose.yml has no TLS
    |> tls(TlsOff)
    |> start_pool

  println("Database connection pool started")
  connection
}
