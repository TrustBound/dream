//// Doc comment example: dream/servers/mist/server, the services.

pub type Services {
  Services(greeting: String)
}

pub fn my_services() -> Services {
  Services(greeting: "Hello from localhost")
}
