//// Router
////
//// Route definitions for the rate limiter example using ETS-backed state.
//// Demonstrates middleware application on specific routes.

import controllers/api_controller.{index, status, welcome}
import dream/context.{type EmptyContext}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import middleware/rate_limit_middleware.{apply_rate_limit_middleware}
import services.{type Services}

/// Create router with rate-limited and public routes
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
  // Public route - no rate limiting
  |> route(method: Get, path: "/", controller: welcome, middleware: [])
  // Rate-limited API endpoint
  |> route(method: Get, path: "/api", controller: index, middleware: [
    apply_rate_limit_middleware,
  ])
  // Rate-limited status endpoint
  |> route(method: Get, path: "/api/status", controller: status, middleware: [
    apply_rate_limit_middleware,
  ])
}
