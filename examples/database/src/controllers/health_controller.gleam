//// Health Controller
////
//// Health check endpoint for load balancers and monitoring.
//// Runs `SELECT 1` against the connection pool to prove the database answers.

import context.{type DatabaseContext}
import dream/http/api.{type Request, type Response}
import dream/http/response.{create_json_response}
import dream/http/status.{ok, service_unavailable}
import dream_postgres/pool.{type Connection}
import dream_postgres/query.{affected, named, query}
import gleam/result.{replace, replace_error}
import services.{type Services}

/// Report whether the app and its database are healthy
///
/// ```gleam
/// import controllers/health_controller.{show}
///
/// pub fn handle_request(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  _request: Request,
  _context: DatabaseContext,
  services: Services,
) -> Response {
  case validate_database(services.database.connection) {
    Ok(_) -> create_json_response(ok, "{\"status\": \"healthy\"}")
    Error(Nil) ->
      create_json_response(service_unavailable, "{\"status\": \"unhealthy\"}")
  }
}

fn validate_database(database: Connection) -> Result(Nil, Nil) {
  "SELECT 1"
  |> query
  |> named("health.check")
  |> affected(database)
  |> replace(Nil)
  |> replace_error(Nil)
}
