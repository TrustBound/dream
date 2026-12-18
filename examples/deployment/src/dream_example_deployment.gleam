//// A Dream app in a container
////
//// It reads its settings from the environment, answers `/health` with the
//// state of its database, and listens on all interfaces.
//// docs/guides/deployment.md builds it with the Dockerfile of this folder and
//// starts it, its database and its migrations with docker-compose.yml.

import dream/context.{type EmptyContext}
import dream/http.{
  type Request, type Response, ok, service_unavailable, text_response,
}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import dream/servers/mist/server
import dream_errors.{type Error}
import dream_postgres/config.{pool_size}
import dream_postgres/error.{type PostgresError, describe_error}
import dream_postgres/pool.{type Connection, start_pool}
import dream_postgres/query.{affected, named, query}
import dream_postgres/url.{parse_database_url}
import envoy
import gleam/int
import gleam/result
import gleam/string

pub type Services {
  Services(check_database: fn() -> Result(Nil, String))
}

pub fn main() {
  let assert Ok(Nil) = start()
}

fn start() -> Result(Nil, String) {
  use database_url <- result.try(
    envoy.get("DATABASE_URL")
    |> result.replace_error("DATABASE_URL is not set"),
  )
  use port <- result.try(read_port())
  use connection <- result.try(connect(database_url))
  let services = Services(check_database: fn() { check_database(connection) })
  server.server()
  |> server.services(services)
  |> server.router(create_router())
  // Listen on all interfaces, so that the container's port reaches the app
  |> server.bind("0.0.0.0")
  |> server.listen(port)
  |> result.map_error(fn(start_error) {
    "the server did not start: " <> string.inspect(start_error)
  })
}

// PORT is optional, but a PORT that is not a number is an error
fn read_port() -> Result(Int, String) {
  case envoy.get("PORT") {
    Error(Nil) -> Ok(3000)
    Ok(value) ->
      int.parse(value)
      |> result.replace_error("PORT must be a number, got: " <> value)
  }
}

fn connect(database_url: String) -> Result(Connection, String) {
  database_url
  |> parse_database_url
  |> result.map(pool_size(_, 5))
  |> result.try(start_pool)
  |> result.map_error(describe_error)
}

fn check_database(connection: Connection) -> Result(Nil, String) {
  "SELECT 1"
  |> query
  |> named("health.check")
  |> affected(connection)
  |> result.replace(Nil)
  |> result.map_error(fn(_error: Error(PostgresError)) {
    "Database unavailable"
  })
}

fn index(
  _request: Request,
  _context: EmptyContext,
  _services: Services,
) -> Response {
  text_response(ok, "Hello from a container!")
}

fn health_check(
  _request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case services.check_database() {
    Ok(Nil) -> text_response(ok, "OK")
    Error(_reason) -> text_response(service_unavailable, "Database unavailable")
  }
}

fn create_router() -> Router(EmptyContext, Services) {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
  |> route(
    method: Get,
    path: "/health",
    controller: health_check,
    middleware: [],
  )
}
