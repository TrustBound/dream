//// BEAM guide: state in the process dictionary, and state in ETS

import dream/http/request.{type Request, Get}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{ok}
import dream/router.{type Router, route, router}
import gleam/dynamic.{type Dynamic}
import gleam/dynamic/decode.{run}
import gleam/int.{to_string}
import gleam/result.{unwrap}
import snippets/beam_guide_cache.{type Table, increment}

pub type Services {
  Services(visits: Table)
}

type Key {
  VisitCount
}

/// Wrong: counts visits in the process dictionary of the process that
/// runs the request
pub fn count_in_process_dictionary(
  _request: Request,
  _context,
  _services: Services,
) -> Response {
  let count = run(get(VisitCount), decode.int) |> unwrap(0)
  let _old = put(VisitCount, count + 1)
  create_text_response(ok, to_string(count + 1))
}

/// Fix: counts visits in an ETS table that every request shares
pub fn count_in_table(
  _request: Request,
  _context,
  services: Services,
) -> Response {
  let count = increment(services.visits, "visits")
  create_text_response(ok, to_string(count))
}

pub fn app_router() -> Router(context, Services) {
  router()
  |> route(
    method: Get,
    path: "/dictionary",
    controller: count_in_process_dictionary,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/table",
    controller: count_in_table,
    middleware: [],
  )
}

@external(erlang, "erlang", "get")
fn get(key: Key) -> Dynamic

@external(erlang, "erlang", "put")
fn put(key: Key, value: Int) -> Dynamic
