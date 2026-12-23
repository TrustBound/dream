//// Architecture reference: dream_postgres
////
//// Builds a connection config, runs a query, and turns the result into a
//// value by the kind of its error.

import dream_errors.{type Error, NotFound}
import dream_postgres/codec.{int, text}
import dream_postgres/config.{
  type Config, TlsOff, database, default_config, host, set_pool_size, tls,
}
import dream_postgres/error.{type PostgresError}
import dream_postgres/pool.{type Connection, start_pool}
import dream_postgres/query.{named, one, parameter, query}
import dream_postgres/row.{single}

pub fn create_database_config() -> Config {
  default_config()
  |> host("localhost")
  |> database("app")
  |> set_pool_size(10)
  // A local database with no TLS. Leave TLS on for a server on a network.
  |> tls(TlsOff)
}

pub fn connect_database() -> Result(Connection, Error(PostgresError)) {
  create_database_config()
  |> start_pool
}

pub fn find_user_name(id: Int, connection: Connection) -> String {
  "SELECT name FROM users WHERE id = $1"
  |> query
  |> named("user.find_name")
  |> parameter(int, id)
  |> one(single(text), connection)
  |> describe_user_name
}

pub fn describe_user_name(result: Result(String, Error(cause))) -> String {
  case result {
    Ok(name) -> name
    Error(NotFound(..)) -> "No such user"
    Error(_other) -> "The database query failed"
  }
}
