//// BEAM guide: `let assert` on user input, and where it belongs

import dream/http/request.{type Request, get_query_param}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{bad_request, ok}
import gleam/int.{parse, to_string}
import gleam/option.{None, Some}

/// Wrong: a page number that is not a number crashes the request
pub fn page_or_crash(request: Request, _context, _services) -> Response {
  let assert Ok(page) = case get_query_param(request.query, "page") {
    Some(text) -> parse(text)
    None -> Ok(1)
  }
  create_text_response(ok, "Page " <> to_string(page))
}

/// Fix: bad input from a client is an expected case, so answer 400
pub fn page(request: Request, _context, _services) -> Response {
  let parsed = get_page_number(request)
  case parsed {
    Ok(page) -> create_text_response(ok, "Page " <> to_string(page))
    Error(Nil) ->
      create_text_response(bad_request, "page must be a whole number")
  }
}

/// Right: at startup, a bad setting is a bug in the deployment. The
/// program stops at once, with a message that says why.
pub fn port_setting(text: String) -> Int {
  let assert Ok(port) = parse(text) as "PORT must be a whole number"
  port
}

fn get_page_number(request: Request) {
  case get_query_param(request.query, "page") {
    Some(text) -> parse(text)
    None -> Ok(1)
  }
}
