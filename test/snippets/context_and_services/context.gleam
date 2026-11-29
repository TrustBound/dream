//// Doc comment example: dream/servers/mist/server.server, with context
//// and services, the context.

import gleam/option.{type Option}

pub type MyContext {
  MyContext(request_id: String, user: Option(String))
}
