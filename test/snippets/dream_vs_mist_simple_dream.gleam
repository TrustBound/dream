import dream/http/api.{type Request, type Response, create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{listen, router, server}

pub fn create_router() {
  router.router()
  |> route(method: Get, path: "/", controller: show_home, middleware: [])
}

pub fn main() {
  let assert Ok(Nil) =
    server()
    |> router(create_router())
    |> listen(3000)
}

fn show_home(_request: Request, _context, _services) -> Response {
  create_text_response(ok, "Hello, World!")
}
