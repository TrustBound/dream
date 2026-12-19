import dream_postgres/config.{
  TlsOff, database, default_config, host, password, pool_size, port, tls, user,
}
import dream_postgres/pool.{type Connection, start_pool}
import gleam/io

pub fn initialize() -> Connection {
  io.println("Connecting to database...")

  let assert Ok(connection) =
    default_config()
    |> host("localhost")
    |> port(5437)
    |> database("tasks_db")
    |> user("postgres")
    |> password("postgres")
    |> pool_size(10)
    // The local database of docker-compose.yml has no TLS
    |> tls(TlsOff)
    |> start_pool

  io.println("Database connection pool started")
  connection
}
