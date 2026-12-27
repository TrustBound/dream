//// Routes for the simple application.

import controllers/cache_controller.{purge}
import controllers/posts_controller.{index}
import controllers/request_data_controller.{
  create_contact, create_signup, search, show_user,
}
import controllers/responses_controller.{download_report, moved, sign_out}
import controllers/visits_controller
import dream/context.{type EmptyContext}
import dream/http/request.{Delete, Get, Other, Post}
import dream/router.{type EmptyServices, type Router, route, router}

/// Register the simple routes and their middleware in dispatch order.
///
/// ```gleam
/// import router.{create_router}
///
/// pub fn application_routes() {
///   create_router()
/// }
/// ```
pub fn create_router() -> Router(EmptyContext, EmptyServices) {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
  |> route(
    method: Get,
    path: "/users/:id/posts/:post_id",
    controller: posts_controller.show,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/users/:id",
    controller: show_user,
    middleware: [],
  )
  |> route(method: Get, path: "/search", controller: search, middleware: [])
  |> route(
    method: Post,
    path: "/signups",
    controller: create_signup,
    middleware: [],
  )
  |> route(
    method: Post,
    path: "/contact",
    controller: create_contact,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/visits",
    controller: visits_controller.show,
    middleware: [],
  )
  |> route(method: Get, path: "/old-home", controller: moved, middleware: [])
  |> route(
    method: Delete,
    path: "/sessions",
    controller: sign_out,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/report.csv",
    controller: download_report,
    middleware: [],
  )
  |> route(
    method: Other("PURGE"),
    path: "/cache",
    controller: purge,
    middleware: [],
  )
}
