//// Doc comment example: dream/servers/mist/server, module "Custom Context
//// and Services", the services.

pub type Services {
  Services(greeting: String)
}

pub fn initialize_services() -> Services {
  Services(greeting: "Hello")
}
