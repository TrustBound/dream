//// Example for the doc of `handler.create`.

import dream/context.{type AppContext, AppContext}
import dream/http/request.{type Request, Get}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{ok}
import dream/router.{route, router}
import dream/servers/mist/handler.{create, handle_request}
import gleam/erlang/process.{send_exit}
import gleam/otp/actor.{type StartError, type Started}
import gleam/otp/static_supervisor.{type Supervisor}
import mist.{bind, new}

pub fn start(port: Int) -> Result(Started(Supervisor), StartError) {
  let app_router =
    router()
    |> route(method: Get, path: "/", controller: hello, middleware: [])
  // A Mist handler: each request gets a fresh AppContext, then the router
  let mist_handler =
    create(
      app_router,
      1_000_000,
      AppContext(request_id: ""),
      Nil,
      with_request_id,
    )
  new(handle_request(_, mist_handler))
  |> bind("127.0.0.1")
  |> mist.port(port)
  |> mist.start
}

pub fn stop(started: Started(Supervisor)) -> Nil {
  send_exit(started.pid)
}

fn hello(_request: Request, _context: AppContext, _services: Nil) -> Response {
  create_text_response(ok, "Hello")
}

fn with_request_id(_context: AppContext, request_id: String) -> AppContext {
  AppContext(request_id: request_id)
}
