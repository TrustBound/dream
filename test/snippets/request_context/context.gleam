//// Doc comment example: dream/servers/mist/server.context, the context.

import gleam/option.{type Option}

pub type MyContext {
  MyContext(request_id: String, user: Option(User))
}

pub type User {
  User(name: String)
}
