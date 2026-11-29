//// Dream vs Mist: read the id parameter in Dream, the services.

pub type User {
  User(id: Int, name: String)
}

pub type Services {
  Services(users: List(User))
}

pub fn initialize_services() -> Services {
  Services(users: [User(id: 1, name: "Ada")])
}
