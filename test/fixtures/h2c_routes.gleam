//// Routes for the h2c tests: a greeting, a path parameter echo, a JSON body and
//// a request body echo, all under /h2c/.

import dream/http/request.{type Request, Get, Post}
import dream/http/response.{type Response, json_response, text_response}
import dream/router.{route, router}

pub fn h2c_router() {
  router()
  |> route(
    method: Get,
    path: "/h2c/hello",
    controller: hello_controller,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/h2c/echo/:value",
    controller: echo_controller,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/h2c/json",
    controller: json_controller,
    middleware: [],
  )
  |> route(
    method: Post,
    path: "/h2c/echo-body",
    controller: echo_body_controller,
    middleware: [],
  )
}

fn hello_controller(_request: Request, _context, _services) -> Response {
  text_response(200, "hello from dream over h2c")
}

fn echo_controller(request: Request, _context, _services) -> Response {
  case request.get_param(request, "value") {
    Ok(param) -> text_response(200, param.value)
    Error(msg) -> text_response(400, msg)
  }
}

fn json_controller(_request: Request, _context, _services) -> Response {
  json_response(200, "{\"greeting\":\"hello from dream over h2c\"}")
}

fn echo_body_controller(request: Request, _context, _services) -> Response {
  case request.body_as_string(request) {
    Ok(body) -> text_response(200, body)
    Error(Nil) -> text_response(400, "Request body is not text")
  }
}
