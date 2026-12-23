//// Users Controller
////
//// Demonstrates CRUD operations for users using type-safe queries that Dream Model generates
//// Handles HTTP concerns: parsing, error mapping, response building.

import context.{type DatabaseContext}
import dream/http/api.{type Request, type Response, require_int, require_json}
import dream/http/response.{create_json_response}
import dream/http/status.{created, ok}
import gleam/result
import models/user.{decoder}
import operations/user_operations.{
  create_user, delete_user, find_users, get_user, set_user,
}
import services.{type Services}
import utilities/response_helpers.{handle_error}
import views/user_view.{list_to_json, record_to_json}

/// List all users
///
/// ```gleam
/// import controllers/users_controller.{index}
///
/// pub fn handle_request(request, context, services) {
///   index(request, context, services)
/// }
/// ```
pub fn index(
  _request: Request,
  _context: DatabaseContext,
  services: Services,
) -> Response {
  let result = {
    let database = services.database.connection
    find_users(database)
  }

  case result {
    Ok(users) -> create_json_response(ok, list_to_json(users))
    Error(failure) -> handle_error(failure)
  }
}

/// Get a single user by ID
///
/// ```gleam
/// import controllers/users_controller.{show}
///
/// pub fn handle_request(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  request: Request,
  _context: DatabaseContext,
  services: Services,
) -> Response {
  let result = {
    use id <- result.try(require_int(request, "id"))
    let database = services.database.connection
    get_user(id, database)
  }

  case result {
    Ok(user_data) -> create_json_response(ok, record_to_json(user_data))
    Error(failure) -> handle_error(failure)
  }
}

/// Create a new user
///
/// ```gleam
/// import controllers/users_controller.{create}
///
/// pub fn handle_request(request, context, services) {
///   create(request, context, services)
/// }
/// ```
pub fn create(
  request: Request,
  _context: DatabaseContext,
  services: Services,
) -> Response {
  let result = {
    use #(name, email) <- result.try(require_json(request, decoder()))
    let database = services.database.connection
    create_user(name, email, database)
  }

  case result {
    Ok(user_data) -> create_json_response(created, record_to_json(user_data))
    Error(failure) -> handle_error(failure)
  }
}

/// Update a user
///
/// ```gleam
/// import controllers/users_controller.{update}
///
/// pub fn handle_request(request, context, services) {
///   update(request, context, services)
/// }
/// ```
pub fn update(
  request: Request,
  _context: DatabaseContext,
  services: Services,
) -> Response {
  let result = {
    use id <- result.try(require_int(request, "id"))
    use #(name, email) <- result.try(require_json(request, decoder()))
    let database = services.database.connection
    set_user(id, name, email, database)
  }

  case result {
    Ok(user_data) -> create_json_response(ok, record_to_json(user_data))
    Error(failure) -> handle_error(failure)
  }
}

/// Delete a user
///
/// ```gleam
/// import controllers/users_controller.{delete}
///
/// pub fn handle_request(request, context, services) {
///   delete(request, context, services)
/// }
/// ```
pub fn delete(
  request: Request,
  _context: DatabaseContext,
  services: Services,
) -> Response {
  let result = {
    use id <- result.try(require_int(request, "id"))
    let database = services.database.connection
    delete_user(id, database)
  }

  case result {
    Ok(_) -> create_json_response(ok, "{\"message\": \"User deleted\"}")
    Error(failure) -> handle_error(failure)
  }
}
