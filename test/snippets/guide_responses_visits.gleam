//// Responses guide: the visit counter of
//// examples/simple/src/controllers/visits_controller.gleam
////
//// The same code as the example, so the test of the guide tests it.

import dream/context.{type EmptyContext}
import dream/http/api.{type Request, type Response}
import dream/http/cookie.{create_cookie, get_cookie_value_by_name}
import dream/http/response.{Response, create_text_response}
import dream/http/status.{ok}
import dream/router.{type EmptyServices}
import gleam/int.{add, parse, to_string}
import gleam/option.{to_result}
import gleam/result.{try, unwrap}

/// GET /visits
///
/// ```gleam
/// import controllers/visits_controller.{show}
///
/// pub fn handle_request(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  let visits =
    get_cookie_value_by_name(request.cookies, "visits")
    |> to_result(Nil)
    |> try(parse)
    |> unwrap(0)
    |> add(1)
  let count = to_string(visits)

  Response(..create_text_response(ok, "Visit number " <> count), cookies: [
    create_cookie("visits", count),
  ])
}
