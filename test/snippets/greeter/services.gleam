//// Doc comment example: dream/servers/mist/server, the services.

pub type Services {
  Services(greeting: String)
}

pub fn initialize_services() -> Services {
  Services(greeting: "Hello from Dream")
}
