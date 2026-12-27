//// Doc comment example: dream/servers/mist/stop

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{router, server, start_with_handle, stop}
import gleam/otp/actor.{type StartError}
import gleam/result.{map}

pub fn test_server(port: Int) -> Result(Nil, StartError) {
  let started =
    server()
    |> router(test_router())
    |> start_with_handle(port)

  // ... use server ...

  // Optional - server will be cleaned up automatically when test exits
  map(started, stop)
}

fn test_router() {
  router.router()
  |> route(method: Get, path: "/test", controller: index, middleware: [])
}

fn index(_request, _context, _services) {
  create_text_response(ok, "test passed")
}
