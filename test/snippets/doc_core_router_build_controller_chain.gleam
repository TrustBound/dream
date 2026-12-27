//// Example for the doc of `router.run_controller_chain`.

import dream/http/request.{type Request}
import dream/http/response.{type Response, Text, create_text_response}
import dream/http/status.{ok}
import dream/router.{type Middleware, Middleware, run_controller_chain}

pub fn handle(request: Request) -> Response {
  // The first middleware is the outermost: "outer(inner(controller))"
  run_controller_chain(
    [wrap("outer"), wrap("inner")],
    controller,
    request,
    Nil,
    Nil,
  )
}

fn controller(_request: Request, _context, _services) -> Response {
  create_text_response(ok, "controller")
}

fn wrap(label: String) -> Middleware(context, services) {
  Middleware(fn(request, context, services, next) {
    let response = next(request, context, services)
    case response.body {
      Text(body) ->
        create_text_response(response.status, label <> "(" <> body <> ")")
      _ -> response
    }
  })
}
