//// Naming: a function named as the value that it gives. `user_decoder`
//// gives a `Decoder(User)`, so it needs no verb. `decoded_user` can fail,
//// and `strict` does not say which thing it gives: both are
//// counterexamples.

import gleam/dynamic/decode.{type Decoder}
import gleam/json.{type DecodeError}

pub type User {
  User(id: Int, name: String)
}

pub fn user_decoder() -> Decoder(User) {
  use id <- decode.field("id", decode.int)
  use name <- decode.field("name", decode.string)
  decode.success(User(id:, name:))
}

pub fn parse_user(text: String) -> Result(User, DecodeError) {
  json.parse(text, user_decoder())
}

pub fn decoded_user(text: String) -> Result(User, DecodeError) {
  json.parse(text, user_decoder())
}

pub fn strict() -> Decoder(User) {
  user_decoder()
}
