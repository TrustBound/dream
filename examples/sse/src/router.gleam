//// Routes for the sse application.

import controllers/sse_controller.{handle_events, handle_named_events}
import dream/controllers/static.{default_config, serve}
import dream/http/request.{Get}
import dream/http/response.{create_text_response}
import dream/http/status.{ok}
import dream/router.{route, router}
import middleware.{add_security_headers, authorize_request, cors}

/// Register the sse routes and their middleware in dispatch order.
///
/// ```gleam
/// import router.{create}
///
/// pub fn application_routes() {
///   create()
/// }
/// ```
pub fn create() {
  router()
  |> route(Get, "/health", fn(_, _, _) { create_text_response(ok, "ok") }, [])
  |> route(
    Get,
    "/client.js",
    fn(request, context, services) {
      serve(
        request: request,
        context: context,
        services: services,
        root: "./assets",
        filepath: "client.js",
        config: default_config(),
      )
    },
    [],
  )
  |> route(Get, "/events", handle_events, [])
  |> route(Get, "/events/named", handle_named_events, [])
  |> route(Get, "/events/cors", handle_events, [
    cors,
  ])
  |> route(Get, "/events/rejected", handle_events, [
    authorize_request,
  ])
  |> route(Get, "/events/stacked", handle_events, [
    cors,
    add_security_headers,
  ])
}
