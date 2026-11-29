//// Doc comment example: dream/servers/mist/server.server, with context
//// and services, the services.

pub type Services {
  Services(greeting: String)
}

pub fn my_services() -> Services {
  Services(greeting: "Hello from Dream")
}
