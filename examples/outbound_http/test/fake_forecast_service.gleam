//// A fake forecast service for the tests: a small Dream server on
//// localhost, with one city for each answer that the app must handle.

import dream/context.{type EmptyContext, EmptyContext}
import dream/http/api.{require_string}
import dream/http/error.{get_error_message}
import dream/http/request.{type Request, Get, InvalidUtf8, Post, ReadFailed}
import dream/http/response.{
  type Response, create_json_response, create_stream_response,
  create_text_response,
}
import dream/router.{type Router, route}
import dream/servers/mist/server.{
  type ServerHandle, context, router, server, services, start_with_handle,
}
import gleam/dynamic/decode.{field, success}
import gleam/erlang/process.{type Subject, new_subject, receive, send}
import gleam/json.{type DecodeError, object, parse, to_string}
import gleam/result.{map_error}
import gleam/string.{inspect}
import gleam/yielder.{from_list}

/// `slow_requests` gets a subject from each request for the city `slow`.
/// The request answers when a message comes on that subject.
pub type FakeServices {
  FakeServices(slow_requests: Subject(Subject(Nil)))
}

/// Starts the fake service on `port`.
pub fn start(
  port: Int,
  slow_requests: Subject(Subject(Nil)),
) -> Result(ServerHandle, String) {
  server()
  |> context(EmptyContext)
  |> services(FakeServices(slow_requests:))
  |> router(fake_router())
  |> start_with_handle(port)
  |> map_error(inspect)
}

fn fake_router() -> Router(EmptyContext, FakeServices) {
  router.router()
  |> route(
    method: Get,
    path: "/v1/forecasts/:city",
    controller: forecast,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/v1/forecasts/:city/hourly",
    controller: hourly,
    middleware: [],
  )
  |> route(
    method: Post,
    path: "/v1/watches",
    controller: create_watch,
    middleware: [],
  )
}

fn forecast(
  request: Request,
  _context: EmptyContext,
  services: FakeServices,
) -> Response {
  case require_string(request, "city") {
    Ok("oslo") ->
      create_json_response(200, "{\"city\":\"oslo\",\"high\":4,\"low\":-2}")
    Ok("lima") ->
      create_json_response(
        200,
        "{\"city\":\"lima\",\"high\":\"warm\",\"low\":18}",
      )
    Ok("broken") -> create_text_response(500, "The database is down")
    Ok("slow") -> answer_when_released(services.slow_requests)
    Ok(city) -> unknown_city(city)
    Error(problem) -> create_text_response(400, get_error_message(problem))
  }
}

// Tells the test that the request came, and waits until the test sends
// a message, at most 1 second.
fn answer_when_released(slow_requests: Subject(Subject(Nil))) -> Response {
  let release = new_subject()
  send(slow_requests, release)
  case receive(release, 1000) {
    Ok(Nil) ->
      create_json_response(200, "{\"city\":\"slow\",\"high\":1,\"low\":0}")
    Error(Nil) -> create_text_response(503, "Nobody released the request")
  }
}

fn hourly(
  request: Request,
  _context: EmptyContext,
  _services: FakeServices,
) -> Response {
  case require_string(request, "city") {
    Ok("oslo") ->
      [<<"06:00 3C\n">>, <<"07:00 4C\n">>, <<"08:00 5C\n">>]
      |> from_list
      |> create_stream_response(200, _, "text/plain")
    Ok(city) -> unknown_city(city)
    Error(problem) -> create_text_response(400, get_error_message(problem))
  }
}

fn create_watch(
  request: Request,
  _context: EmptyContext,
  _services: FakeServices,
) -> Response {
  create_watch_response(request)
}

fn watch_response(city: Result(String, DecodeError)) -> Response {
  case city {
    Ok(city) ->
      object([
        #("id", json.string("watch-" <> city)),
        #("city", json.string(city)),
      ])
      |> to_string
      |> create_json_response(201, _)
    Error(problem) -> create_text_response(400, inspect(problem))
  }
}

fn unknown_city(city: String) -> Response {
  create_json_response(404, "{\"error\":\"unknown city " <> city <> "\"}")
}

fn create_watch_response(request: Request) {
  case request.get_body_as_string(request) {
    Ok(body) ->
      watch_response(parse(body, field("city", decode.string, success)))
    Error(ReadFailed(_)) -> create_text_response(400, "The request ended early")
    Error(InvalidUtf8) -> create_text_response(400, "The body is not text")
  }
}
