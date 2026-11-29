//// Doc comment example: dream/servers/mist/server, module "Custom Context
//// and Services", the context.

import gleam/option.{type Option}

pub type MyContext {
  MyContext(request_id: String, user: Option(User), session: Session)
}

pub type User {
  User(name: String)
}

pub type Session {
  Session(values: List(#(String, String)))
}

pub fn empty_session() -> Session {
  Session(values: [])
}
