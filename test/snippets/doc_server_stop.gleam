//// Doc comment example: dream/servers/mist/stop

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{listen_with_handle, router, server, stop}
import gleam/otp/actor
import gleam/result

pub fn test_server(port: Int) -> Result(Nil, actor.StartError) {
  let started =
    server()
    |> router(test_router())
    |> listen_with_handle(port)

  // ... use server ...

  // Optional - server will be cleaned up automatically when test exits
  result.map(started, stop)
}

fn test_router() {
  router.router()
  |> route(method: Get, path: "/test", controller: index, middleware: [])
}

fn index(_request, _context, _services) {
  text_response(ok, "test passed")
}
