//// Architecture reference: why no closures
////
//// Two controllers that return the same answer. The first one hides the
//// database in a closure. The second one gets it from Services.

import dream/context.{type EmptyContext}
import dream/http/api.{type Request, type Response, create_text_response, ok}
import dream/router.{type EmptyServices}
import gleam/int.{to_string}
import gleam/list.{length}

pub type Database {
  Database(user_names: List(String))
}

pub type Services {
  Services(database: Database)
}

// Bad: the closure hides the database
pub fn create_handler(
  database: Database,
) -> fn(Request, EmptyContext, EmptyServices) -> Response {
  fn(_request, _context, _services) { count_users(database) }
}

// Good: the database comes in as a parameter
pub fn handle_request(
  _request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  let database = services.database
  count_users(database)
}

fn count_users(database: Database) -> Response {
  let count = length(database.user_names)
  create_text_response(ok, to_string(count))
}
