//// The routes of the notes app

import dream/context.{type EmptyContext}
import dream/http/request.{Delete, Get, Post, Put}
import dream/router.{type Router, route, router}
import notes/notes_controller.{create, delete, update}
import notes/search_controller.{search}
import notes/services.{type Services}

/// Register the notes routes and their middleware in dispatch order.
///
/// ```gleam
/// import notes/router.{create_router}
///
/// pub fn application_routes() {
///   create_router()
/// }
/// ```
pub fn create_router() -> Router(EmptyContext, Services) {
  router()
  |> route(method: Post, path: "/notes", controller: create, middleware: [])
  |> route(method: Put, path: "/notes/:id", controller: update, middleware: [])
  |> route(
    method: Delete,
    path: "/notes/:id",
    controller: delete,
    middleware: [],
  )
  |> route(method: Get, path: "/search", controller: search, middleware: [])
}
