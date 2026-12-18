//// Database Initialization for multi-format example

import dream_postgres/config.{
  TlsOff, database, default_config, host, password, pool_size, port, tls, user,
}
import dream_postgres/error.{describe_error}
import dream_postgres/pool.{type Connection, start_pool}
import gleam/result

pub type DatabaseService {
  DatabaseService(connection: Connection)
}

pub fn init_database() -> Result(DatabaseService, String) {
  default_config()
  |> host("localhost")
  |> port(5435)
  |> database("dream_example_multi_format_db")
  |> user("postgres")
  |> password("postgres")
  |> pool_size(10)
  // The local database of docker-compose.yml has no TLS
  |> tls(TlsOff)
  |> start_pool
  |> result.map(DatabaseService)
  |> result.map_error(describe_error)
}
