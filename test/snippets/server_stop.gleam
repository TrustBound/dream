//// Doc comment example: dream/servers/mist/server.stop, the test that starts and
//// stops the server.

import dream/servers/mist/server.{listen_with_handle, router, server, stop}
import gleam/otp/actor
import gleam/result
import snippets/server_stop/routes.{test_router}

pub fn test_server(port: Int) -> Result(Nil, actor.StartError) {
  let started =
    server()
    |> router(test_router())
    |> listen_with_handle(port)

  // ... use server ...

  // Optional - server will be cleaned up automatically when test exits
  result.map(started, stop)
}
