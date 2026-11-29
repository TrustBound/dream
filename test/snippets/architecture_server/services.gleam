//// Architecture reference: the server, the services.

import snippets/architecture_server/context.{type User, User}

pub type Database {
  Database(users: List(User))
}

pub type Services {
  Services(database: Database)
}

pub fn initialize_services() -> Services {
  let database = Database(users: [User(name: "Ada")])
  Services(database: database)
}
