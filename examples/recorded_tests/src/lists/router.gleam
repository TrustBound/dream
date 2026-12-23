//// Routes for the lists application.

import dream/context.{type EmptyContext}
import dream/http/request.{Get, Post}
import dream/router.{type Router, route, router}
import lists/lists_controller.{create, index, share, show}
import lists/services.{type Services}

/// Register the lists routes and their middleware in dispatch order.
///
/// ```gleam
/// import lists/router.{create_router}
///
/// pub fn application_routes() {
///   create_router()
/// }
/// ```
pub fn create_router() -> Router(EmptyContext, Services) {
  router()
  |> route(method: Get, path: "/lists", controller: index, middleware: [])
  |> route(method: Post, path: "/lists", controller: create, middleware: [])
  |> route(method: Get, path: "/lists/:id", controller: show, middleware: [])
  |> route(
    method: Get,
    path: "/lists/:id/share",
    controller: share,
    middleware: [],
  )
}
