//// Routes for the outbound http application.

import controllers/forecasts_controller.{hourly, show, watch}
import dream/context.{type EmptyContext}
import dream/http/request.{Get, Post}
import dream/router.{type Router, route, router}
import services.{type Services}

/// Register the outbound http routes and their middleware in dispatch order.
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
    path: "/forecasts/:city",
    controller: show,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/forecasts/:city/hourly",
    controller: hourly,
    middleware: [],
  )
  |> route(
    method: Post,
    path: "/forecasts/:city/watches",
    controller: watch,
    middleware: [],
  )
}
