//// Routes for the fake api application.

import controllers/news_controller.{headlines, live}
import dream/context.{type EmptyContext}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import services.{type Services}

/// Register the fake api routes and their middleware in dispatch order.
///
/// ```gleam
/// import router.{create_router}
///
/// pub fn application_routes() {
///   create_router()
/// }
/// ```
pub fn create_router() -> Router(EmptyContext, Services) {
  router()
  |> route(
    method: Get,
    path: "/headlines",
    controller: headlines,
    middleware: [],
  )
  |> route(method: Get, path: "/live", controller: live, middleware: [])
}
