//// Deployment guide: the services.

pub type Services {
  Services(check_database: fn() -> Result(Nil, String))
}
