//// Doc comment example: dream/servers/mist/server.listen_with_handle, the
//// test that starts and stops the server.

import dream/servers/mist/server.{listen_with_handle, router, server, stop}
import dream_http_client/client
import gleam/http
import snippets/server_handle/routes.{test_router}

pub fn test_server(port: Int) -> Result(String, String) {
  // Start server and get handle
  let started =
    server()
    |> router(test_router())
    |> listen_with_handle(port)

  case started {
    Ok(handle) -> {
      // Make test requests
      let response =
        client.new()
        |> client.scheme(http.Http)
        |> client.host("localhost")
        |> client.port(port)
        |> client.path("/test")
        |> client.send()

      // Stop the server
      stop(handle)
      response_body(response)
    }
    Error(_start_error) -> Error("server did not start")
  }
}

fn response_body(
  response: Result(client.HttpResponse, client.SendError),
) -> Result(String, String) {
  case response {
    Ok(client.HttpResponse(body:, ..)) -> Ok(body)
    Error(_send_error) -> Error("request failed")
  }
}
