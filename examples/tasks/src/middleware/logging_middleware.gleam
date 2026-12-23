//// Logging middleware - request/response logging

import context.{type TasksContext}
import dream/http/request.{type Request}
import dream/http/response.{type Response}
import gleam/int.{to_string}
import gleam/io.{println}
import services.{type Services}

/// Record the request and pass it on to the task controller.
///
/// ```gleam
/// import middleware/logging_middleware.{apply_logging_middleware}
///
/// pub fn process_request(request, context, services, next) {
///   apply_logging_middleware(request, context, services, next)
/// }
/// ```
pub fn apply_logging_middleware(
  request: Request,
  context: TasksContext,
  services: Services,
  next: fn(Request, TasksContext, Services) -> Response,
) -> Response {
  // Log request
  println(request.path <> " → processing...")

  // Call next middleware/controller
  let response = next(request, context, services)

  // Log response
  println(request.path <> " → " <> to_string(response.status))

  response
}
