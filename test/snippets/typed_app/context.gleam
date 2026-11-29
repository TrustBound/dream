//// Example for the doc comment of the `dream/dream.Dream` type, the context.

import gleam/option.{type Option}

pub type MyContext {
  MyContext(request_id: String, user: Option(User))
}

pub type User {
  User(name: String)
}
