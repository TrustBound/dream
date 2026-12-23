//// Doc comment example: dream/servers/mist/shutdown_gracefully

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{
  router, server, shutdown_gracefully, start_with_handle,
}
import gleam/otp/actor.{type StartError}
import gleam/result.{map}

pub fn serve_then_stop(port: Int) -> Result(Nil, StartError) {
  let started =
    server()
    |> router(app_router())
    |> start_with_handle(port)

  // Let running requests finish, but wait at most 30 seconds
  map(started, shutdown_gracefully(_, within: 30_000))
}

fn app_router() {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context, _services) {
  create_text_response(ok, "Hello")
}
