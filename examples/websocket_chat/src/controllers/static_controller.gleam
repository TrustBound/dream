//// Serve assets requested by the chat page.

import dream/context.{type EmptyContext}
import dream/controllers/static.{default_config, remove_index, serve}
import dream/http/error.{get_error_message}
import dream/http/request.{type Request, get_param}
import dream/http/response.{type Response, create_html_response}
import dream/http/status.{bad_request}
import services.{type Services}

/// Serve static assets (CSS, JS, etc.)
///
/// ```gleam
/// import controllers/static_controller.{handle_assets}
///
/// pub fn handle_request(request, context, services) {
///   handle_assets(request, context, services)
/// }
/// ```
pub fn handle_assets(
  request: Request,
  context: EmptyContext,
  services: Services,
) -> Response {
  case get_param(request, "filepath") {
    Ok(param) ->
      serve(
        request: request,
        context: context,
        services: services,
        root: "./assets",
        filepath: param.raw,
        config: default_config() |> remove_index(),
      )
    Error(failure) ->
      create_html_response(
        bad_request,
        "<h1>Error</h1><p>" <> get_error_message(failure) <> "</p>",
      )
  }
}
