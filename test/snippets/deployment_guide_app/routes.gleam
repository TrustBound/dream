//// Deployment guide: the health check and the router.

import dream/context.{type EmptyContext}
import dream/http.{
  type Request, type Response, ok, service_unavailable, text_response,
}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import snippets/deployment_guide_app/services.{type Services}

pub fn health_check(
  _request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case services.check_database() {
    Ok(Nil) -> text_response(ok, "OK")
    Error(_reason) -> text_response(service_unavailable, "Database unavailable")
  }
}

pub fn create_router() -> Router(EmptyContext, Services) {
  router()
  |> route(
    method: Get,
    path: "/health",
    controller: health_check,
    middleware: [],
  )
}
