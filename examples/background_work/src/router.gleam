//// The routes of the app

import dream/context.{type EmptyContext}
import dream/http/request.{Get, Post}
import dream/router.{type Router, route, router}
import jobs_controller.{create, show}
import services.{type Services}

/// Register the background work routes and their middleware in dispatch order.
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
  |> route(method: Post, path: "/jobs", controller: create, middleware: [])
  |> route(method: Get, path: "/jobs/:id", controller: show, middleware: [])
}
