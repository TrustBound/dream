//// Architecture reference: the server, the context.

import gleam/option.{type Option}

pub type User {
  User(name: String)
}

pub type MyContext {
  MyContext(request_id: String, user: Option(User))
}
