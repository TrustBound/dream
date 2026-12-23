//// Response helper utilities
////
//// Common helpers for handling responses in controllers.

import dream/http/api.{type Error, type Response}
import dream/http/error.{
  BadRequest, Conflict, Forbidden, InternalServerError, NotFound, Unauthorized,
  UnprocessableContent,
}
import types/tag.{type Tag}
import types/task.{type Task}
import views/errors.{
  conflict, create_bad_request, create_not_found, create_unprocessable_content,
  forbidden, internal_error, unauthorized,
}

/// Handle Dream errors and convert to appropriate HTTP responses
///
/// ```gleam
/// import utilities/response_helpers.{handle_error}
///
/// pub fn preview(failure) {
///   handle_error(failure)
/// }
/// ```
pub fn handle_error(failure: Error) -> Response {
  case failure {
    BadRequest(message) -> create_bad_request(message)
    Unauthorized(message) -> unauthorized(message)
    Forbidden(message) -> forbidden(message)
    NotFound(message) -> create_not_found(message)
    Conflict(message) -> conflict(message)
    UnprocessableContent(message) -> create_unprocessable_content(message)
    InternalServerError(_message) -> internal_error()
  }
}

/// Extract task from a task-tags pair
///
/// ```gleam
/// import utilities/response_helpers.{get_task_from_pair}
///
/// pub fn load_example(pair) {
///   get_task_from_pair(pair)
/// }
/// ```
pub fn get_task_from_pair(pair: #(Task, List(Tag))) -> Task {
  pair.0
}

/// Extract tags indexed by task ID from a task-tags pair
///
/// ```gleam
/// import utilities/response_helpers.{get_tags_by_task}
///
/// pub fn load_example(pair) {
///   get_tags_by_task(pair)
/// }
/// ```
pub fn get_tags_by_task(pair: #(Task, List(Tag))) -> #(Int, List(Tag)) {
  #({ pair.0 }.id, pair.1)
}
