//// API design rule 2: what does the work comes after the subject. The calls
//// are the query pipe of dream_postgres.
//// The functions and types below the example stand in for a real package,
//// so the test needs no database and no network.

import gleam/option.{type Option, None}

pub type Connection {
  Connection
}

pub type User {
  User(id: Int, email: String, name: String)
}

pub type Query {
  Query(sql: String, parameters: List(String))
}

pub type Codec(value) {
  Codec(name: String)
}

pub type RowReader(row) {
  RowReader(columns: Int)
}

pub const text: Codec(String) = Codec(name: "text")

pub fn find_user(
  email: String,
  connection: Connection,
) -> Result(Option(User), Nil) {
  "SELECT id, email, name FROM users WHERE email = $1"
  |> query
  |> parameter(text, email)
  |> maybe_one(user_row(), connection)
}

pub fn query(sql: String) -> Query {
  Query(sql:, parameters: [])
}

pub fn parameter(query: Query, codec: Codec(value), _value: value) -> Query {
  Query(..query, parameters: [codec.name, ..query.parameters])
}

pub fn user_row() -> RowReader(User) {
  RowReader(columns: 3)
}

pub fn maybe_one(
  _query: Query,
  _row: RowReader(row),
  _connection: Connection,
) -> Result(Option(row), Nil) {
  Ok(None)
}
