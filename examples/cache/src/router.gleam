//// The routes of the shop

import dream/context.{type EmptyContext}
import dream/http/request.{Get, Put}
import dream/router.{type Router, route, router}
import products_controller.{show, update}
import services.{type Services}

/// Register the cache routes and their middleware in dispatch order.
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
  |> route(method: Get, path: "/products/:id", controller: show, middleware: [])
  |> route(
    method: Put,
    path: "/products/:id",
    controller: update,
    middleware: [],
  )
}
