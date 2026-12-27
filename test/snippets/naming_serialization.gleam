//// Naming conventions: Serialization
////
//// `serialize_{noun}` encodes a value to store or send it.
//// `deserialize_{noun}` decodes it again.

import gleam/bit_array.{from_string}
import gleam/dynamic/decode.{type Decoder, field, success}
import gleam/int
import gleam/json.{type DecodeError, object}
import gleam/result.{try}
import gleam/string.{split_once}

pub type User {
  User(id: Int, name: String)
}

pub type Session {
  Session(id: String, user_id: Int)
}

pub fn serialize_user(user: User) -> String {
  object([#("id", json.int(user.id)), #("name", json.string(user.name))])
  |> json.to_string
}

pub fn serialize_session(session: Session) -> BitArray {
  from_string(session.id <> ":" <> int.to_string(session.user_id))
}

pub fn deserialize_user(text: String) -> Result(User, DecodeError) {
  json.parse(text, user_decoder())
}

pub fn deserialize_session(bytes: BitArray) -> Result(Session, Nil) {
  use text <- try(bit_array.to_string(bytes))
  use #(id, user_id_text) <- try(split_once(text, ":"))
  use user_id <- try(int.parse(user_id_text))
  Ok(Session(id:, user_id:))
}

fn user_decoder() -> Decoder(User) {
  use id <- field("id", decode.int)
  use name <- field("name", decode.string)
  success(User(id:, name:))
}
