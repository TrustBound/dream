import dream/context.{new_context}
import dream/dream.{route_request}
import dream/http/request.{Get}
import dream/http/response.{type Response}
import dream/router.{EmptyServices, route, router}
import fixtures/handler.{id_param_handler, test_handler}
import fixtures/request.{create_request} as _

pub fn show_home() -> Response {
  let request = create_request(Get, "/")

  router()
  |> route(method: Get, path: "/", controller: test_handler, middleware: [])
  |> route_request(request, new_context("test"), EmptyServices)
}

pub fn show_user() -> Response {
  let request = create_request(Get, "/users/42")

  router()
  |> route(
    method: Get,
    path: "/users/:id",
    controller: id_param_handler,
    middleware: [],
  )
  |> route_request(request, new_context("test"), EmptyServices)
}
