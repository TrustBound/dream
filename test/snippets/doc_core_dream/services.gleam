//// Examples for the doc comments of the `dream/dream` functions, the services.

pub type MyServices {
  MyServices(database_url: String)
}

pub fn my_services() -> MyServices {
  MyServices(database_url: "postgres://localhost/app")
}
