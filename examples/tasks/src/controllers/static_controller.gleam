//// Static file serving controller

import context.{type TasksContext}
import dream/controllers/static.{default_config, serve}
import dream/http/api.{type Request, type Response}
import dream/http/request.{get_param}
import services.{type Services}
import utilities/response_helpers.{handle_error}

/// Serve static files from /public directory
///
/// ```gleam
/// import controllers/static_controller.{serve_public}
///
/// pub fn handle_request(request, context, services) {
///   serve_public(request, context, services)
/// }
/// ```
pub fn serve_public(
  request: Request,
  context: TasksContext,
  services: Services,
) -> Response {
  case get_param(request, "filepath") {
    Ok(param) ->
      serve(
        request: request,
        context: context,
        services: services,
        root: "./public",
        filepath: param.raw,
        config: default_config(),
      )
    Error(failure) -> handle_error(failure)
  }
}
