//// Naming conventions: Lifecycle Management
////
//// `start_{noun}` and `stop_{noun}` run and halt a service. `init_{noun}`
//// prepares a resource, and `shutdown_{noun}` closes it cleanly.

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{
  type ServerHandle, router, server, start_with_handle, stop,
}
import gleam/result.{try}

pub type DatabaseConfig {
  DatabaseConfig(url: String, pool_size: Int)
}

pub type Database {
  Database(url: String, connections: Int)
}

pub type Services {
  Services(database: Database)
}

pub fn start_server(port: Int) {
  server()
  |> router(app_router())
  |> start_with_handle(port)
}

pub fn stop_server(handle: ServerHandle) -> Nil {
  stop(handle)
}

pub fn init_database(config: DatabaseConfig) -> Result(Database, String) {
  case config.pool_size > 0 {
    True -> Ok(Database(url: config.url, connections: config.pool_size))
    False -> Error("pool_size must be greater than 0")
  }
}

pub fn init_services(config: DatabaseConfig) -> Result(Services, String) {
  use database <- try(init_database(config))
  Ok(Services(database:))
}

pub fn shutdown_database(database: Database) -> Database {
  Database(..database, connections: 0)
}

pub fn shutdown_services(services: Services) -> Services {
  Services(database: shutdown_database(services.database))
}

fn app_router() {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context, _services) {
  create_text_response(ok, "Home")
}
