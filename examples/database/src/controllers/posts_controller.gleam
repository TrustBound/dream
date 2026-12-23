//// Posts Controller
////
//// Demonstrates CRUD operations for posts with user relationships using type-safe queries that Dream Model generates
//// Handles HTTP concerns: parsing, error mapping, response building.

import context.{type DatabaseContext}
import dream/http/api.{type Request, type Response, require_int, require_json}
import dream/http/response.{create_json_response}
import dream/http/status.{created, ok}
import gleam/result
import models/post.{decoder}
import operations/post_operations.{create_post, find_posts, get_post}
import services.{type Services}
import utilities/response_helpers.{handle_error}
import views/post_view.{list_to_json, record_to_json}

/// List all posts for a user
///
/// ```gleam
/// import controllers/posts_controller.{index}
///
/// pub fn handle_request(request, context, services) {
///   index(request, context, services)
/// }
/// ```
pub fn index(
  request: Request,
  _context: DatabaseContext,
  services: Services,
) -> Response {
  let result = {
    use user_id <- result.try(require_int(request, "user_id"))
    let database = services.database.connection
    find_posts(user_id, database)
  }

  case result {
    Ok(posts) -> create_json_response(ok, list_to_json(posts))
    Error(failure) -> handle_error(failure)
  }
}

/// Get a single post by ID
///
/// ```gleam
/// import controllers/posts_controller.{show}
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
    get_post(id, database)
  }

  case result {
    Ok(post_data) -> create_json_response(ok, record_to_json(post_data))
    Error(failure) -> handle_error(failure)
  }
}

/// Create a new post for a user
///
/// ```gleam
/// import controllers/posts_controller.{create}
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
    use user_id <- result.try(require_int(request, "user_id"))
    use #(title, content) <- result.try(require_json(request, decoder()))
    let database = services.database.connection
    create_post(user_id, title, content, database)
  }

  case result {
    Ok(post_data) -> create_json_response(created, record_to_json(post_data))
    Error(failure) -> handle_error(failure)
  }
}
