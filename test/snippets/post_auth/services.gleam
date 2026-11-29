//// Dream vs raw Mist: authentication with Dream, the services.

import snippets/post_auth/context.{type User, User}

pub type Services {
  Services(users_by_token: List(#(String, User)))
}

pub fn initialize_services() -> Services {
  Services(users_by_token: [#("Bearer secret-token", User(name: "Ada"))])
}
