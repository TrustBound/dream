//// Dream vs raw Mist: authentication with Dream, the context.
////
//// The auth middleware puts the user in the context.

import gleam/option.{type Option}

pub type User {
  User(name: String)
}

pub type Context {
  Context(request_id: String, user: Option(User))
}
