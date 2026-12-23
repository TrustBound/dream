//// Routes for the websocket chat application.

import controllers/chat.{handle_chat_upgrade}
import controllers/home.{show}
import controllers/static_controller.{handle_assets}
import dream/http/request.{Get}
import dream/router.{route, router}

/// Create the application router
///
/// Sets up all routes for the chat application.
///
/// ## Example
///
/// ```gleam
/// import router.{create}
///
/// pub fn application_routes() {
///   create()
/// }
/// ```
pub fn create() {
  router()
  |> route(Get, "/", show, [])
  |> route(Get, "/chat", handle_chat_upgrade, [])
  |> route(Get, "/assets/**filepath", handle_assets, [])
}
