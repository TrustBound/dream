//// Router for multi-format example

import context.{type AppContext}
import controllers/products_controller.{index, show}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import services.{type Services}

/// Register the multi format routes and their middleware in dispatch order.
///
/// ```gleam
/// import router.{create_router}
///
/// pub fn application_routes() {
///   create_router()
/// }
/// ```
pub fn create_router() -> Router(AppContext, Services) {
  router()
  |> route(Get, "/products/:id", show, [])
  |> route(Get, "/products", index, [])
}
