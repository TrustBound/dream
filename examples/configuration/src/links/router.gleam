//// Routes for the configuration application.

import dream/context.{type EmptyContext}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import links/services.{type Services}
import links/share_controller.{share}

/// Register the links routes and their middleware in dispatch order.
///
/// ```gleam
/// import links/router.{create_router}
///
/// pub fn application_routes() {
///   create_router()
/// }
/// ```
pub fn create_router() -> Router(EmptyContext, Services) {
  router()
  |> route(
    method: Get,
    path: "/items/:id/share",
    controller: share,
    middleware: [],
  )
}
