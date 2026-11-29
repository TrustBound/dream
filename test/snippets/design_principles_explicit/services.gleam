//// Design principles: explicit configuration, the services.

pub type Services {
  Services(database_url: String)
}

pub fn initialize_services() -> Services {
  Services(database_url: "postgres://localhost/app")
}
