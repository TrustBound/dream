//// A Dream app in a container
////
//// It reads its settings from the environment, answers `/health` with the
//// state of its database, and listens on all interfaces.
//// docs/guides/deployment.md builds it with the Dockerfile of this folder and
//// starts it, its database and its migrations with docker-compose.yml.

import dream/context.{type EmptyContext}
import dream/http/api.{
  type Request, type Response, create_text_response, ok, service_unavailable,
}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import dream/servers/mist/server.{bind, listen}
import dream_errors.{type Error}
import dream_postgres/config.{set_pool_size}
import dream_postgres/error.{type PostgresError, format_error}
import dream_postgres/pool.{type Connection, start_pool}
import dream_postgres/query.{affected, named, query}
import dream_postgres/url.{parse_database_url}
import envoy.{get}
import gleam/int.{parse}
import gleam/io.{println_error}
import gleam/result.{map, map_error, replace, replace_error, try}
import gleam/string.{inspect}

/// The request handlers share the database readiness check.
pub type Services {
  /// Provide the database readiness check to the controllers.
  Services(check_database: fn() -> Result(Nil, String))
}

/// Start the deployment application and listen for incoming requests.
///
/// ```gleam
/// import dream_example_deployment.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() {
  let assert Ok(Nil) = start()
}

fn start() -> Result(Nil, String) {
  use database_url <- try(
    get("DATABASE_URL")
    |> replace_error("DATABASE_URL is not set"),
  )
  use port <- try(read_port())
  use connection <- try(connect(database_url))
  let services =
    Services(check_database: fn() { validate_database(connection) })
  server.server()
  |> server.services(services)
  |> server.router(create_router())
  // Listen on all interfaces, so that the container's port reaches the app
  |> bind("0.0.0.0")
  |> listen(port)
  |> map_error(fn(start_error) {
    "the server did not start: " <> inspect(start_error)
  })
}

// PORT is optional, but a PORT that is not a number is an error
fn read_port() -> Result(Int, String) {
  case get("PORT") {
    Error(Nil) -> Ok(3000)
    Ok(value) ->
      parse(value)
      |> replace_error("PORT must be a number, got: " <> value)
  }
}

fn connect(database_url: String) -> Result(Connection, String) {
  database_url
  |> parse_database_url
  |> map(set_pool_size(_, 5))
  |> try(start_pool)
  |> map_error(format_error)
}

fn validate_database(connection: Connection) -> Result(Nil, String) {
  "SELECT 1"
  |> query
  |> named("health.check")
  |> affected(connection)
  |> replace(Nil)
  |> map_error(fn(_error: Error(PostgresError)) { "Database unavailable" })
}

fn index(
  _request: Request,
  _context: EmptyContext,
  _services: Services,
) -> Response {
  create_text_response(ok, "Hello from a container!")
}

fn health_check(
  _request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case services.check_database() {
    Ok(Nil) -> create_text_response(ok, "OK")
    Error(reason) -> {
      println_error("Database unavailable. " <> reason)
      create_text_response(service_unavailable, "Database unavailable")
    }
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
