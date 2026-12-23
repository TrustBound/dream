//// Getting started guide: the app of examples/simplest/src/main.gleam
////
//// The same code as the example, so the test of the guide tests the code
//// that the guide runs.

import dream/context.{type EmptyContext}
import dream/http/request.{type Request, Get}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{ok}
import dream/router.{type EmptyServices, type Router, route}
import dream/servers/mist/server.{bind, listen, router, server}

/// The controller of GET / - returns "Hello, World!"
///
/// ```gleam
/// import main.{index}
///
/// pub fn preview(request, context, services) {
///   index(request, context, services)
/// }
/// ```
pub fn index(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_text_response(ok, "Hello, World!")
}

/// The routes of the app. Public, so a test can send requests through them.
///
/// ```gleam
/// import main.{app_router}
///
/// pub fn preview() {
///   app_router()
/// }
/// ```
pub fn app_router() -> Router(EmptyContext, EmptyServices) {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

/// Starts the server on localhost, port 3000
///
/// ```gleam
/// import main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() {
  let assert Ok(Nil) =
    server()
    |> router(app_router())
    |> bind("localhost")
    |> listen(3000)
}
