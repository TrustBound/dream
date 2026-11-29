//// Routes for the builder order tests. Two routers that serve GET /: one whose
//// type is generic, and one typed by OrderContext and OrderServices.

import dream/http/request.{Get}
import dream/http/response.{text_response}
import dream/http/status
import dream/router.{type Router, route, router}

pub type OrderContext {
  OrderContext(name: String)
}

pub type OrderServices {
  OrderServices(greeting: String)
}

fn order_controller(_request, _context, _services) {
  text_response(status.ok, "Served in order")
}

fn typed_controller(_request, context: OrderContext, services: OrderServices) {
  text_response(status.ok, context.name <> ": " <> services.greeting)
}

/// A router whose controller ignores the context and services types, so its
/// type is generic.
pub fn generic_router() -> Router(context, services) {
  router()
  |> route(method: Get, path: "/", controller: order_controller, middleware: [])
}

pub fn typed_router() -> Router(OrderContext, OrderServices) {
  router()
  |> route(method: Get, path: "/", controller: typed_controller, middleware: [])
}
