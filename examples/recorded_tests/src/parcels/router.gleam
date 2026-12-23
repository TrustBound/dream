//// Routes for the parcels application.

import dream/context.{type EmptyContext}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import parcels/parcels_controller.{show}
import parcels/services.{type Services}

/// Register the parcels routes and their middleware in dispatch order.
///
/// ```gleam
/// import parcels/router.{create_router}
///
/// pub fn application_routes() {
///   create_router()
/// }
/// ```
pub fn create_router() -> Router(EmptyContext, Services) {
  router()
  |> route(
    method: Get,
    path: "/parcels/:code",
    controller: show,
    middleware: [],
  )
}
