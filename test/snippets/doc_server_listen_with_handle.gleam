//// Doc comment example: dream/servers/mist/listen_with_handle

import dream/http/request.{Get}
import dream/http/response.{create_text_response}
import dream/http/status.{ok}
import dream/router.{route}
import dream/servers/mist/server.{router, server, start_with_handle, stop}
import dream_http_client/client.{
  type HttpResponse, type SendError, body_text, host, new, path, scheme, send,
}
import gleam/http.{Http}
import gleam/result.{replace_error}

pub fn test_server(port: Int) -> Result(String, String) {
  // Start server and get handle
  let started =
    server()
    |> router(test_router())
    |> start_with_handle(port)

  case started {
    Ok(handle) -> {
      // Make test requests
      let response =
        new()
        |> scheme(Http)
        |> host("localhost")
        |> client.port(port)
        |> path("/test")
        |> send()

      // Stop the server
      stop(handle)
      response_body(response)
    }
    Error(_start_error) -> Error("server did not start")
  }
}

fn response_body(
  response: Result(HttpResponse, SendError),
) -> Result(String, String) {
  case response {
    Ok(response) ->
      body_text(response)
      |> replace_error("the body is not text")
    Error(_send_error) -> Error("request failed")
  }
}

fn test_router() {
  router.router()
  |> route(method: Get, path: "/test", controller: index, middleware: [])
}

fn index(_request, _context, _services) {
  create_text_response(ok, "test passed")
}
