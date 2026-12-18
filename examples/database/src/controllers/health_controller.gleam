//// Health Controller
////
//// Health check endpoint for load balancers and monitoring.
//// Runs `SELECT 1` against the connection pool to prove the database answers.

import context.{type DatabaseContext}
import dream/http.{type Request, type Response}
import dream/http/response.{json_response}
import dream/http/status
import dream_postgres/pool.{type Connection}
import dream_postgres/query.{affected, named, query}
import gleam/result
import services.{type Services}

/// Report whether the app and its database are healthy
pub fn show(
  _request: Request,
  _context: DatabaseContext,
  services: Services,
) -> Response {
  case check_database(services.database.connection) {
    Ok(_) -> json_response(status.ok, "{\"status\": \"healthy\"}")
    Error(_) ->
      json_response(status.service_unavailable, "{\"status\": \"unhealthy\"}")
  }
}

fn check_database(db: Connection) -> Result(Nil, Nil) {
  "SELECT 1"
  |> query
  |> named("health.check")
  |> affected(db)
  |> result.replace(Nil)
  |> result.replace_error(Nil)
}
