//// Routes for the custom context application.

import context.{type AuthContext}
import controllers/posts_controller.{index, show}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import middleware/admin_middleware.{apply_admin_middleware}
import middleware/auth_middleware.{apply_auth_middleware}
import services.{type Services}

/// Register the custom context routes and their middleware in dispatch order.
///
/// ```gleam
/// import router.{create_router}
///
/// pub fn application_routes() {
///   create_router()
/// }
/// ```
pub fn create_router() -> Router(AuthContext, Services) {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
  |> route(
    method: Get,
    path: "/users/:id/posts/:post_id",
    controller: show,
    middleware: [apply_auth_middleware],
  )
  |> route(method: Get, path: "/admin", controller: index, middleware: [
    apply_auth_middleware,
    apply_admin_middleware,
  ])
}
