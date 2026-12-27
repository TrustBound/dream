//// Tests for dream/servers/mist/handler module.
////
//// The handler takes a mist request. The tests that call it build one with
//// a test connection from fixtures/mist_connection, so they need no server.
//// The integration tests cover the end-to-end behavior with a real server.

import dream/context.{type AppContext}
import dream/http/request.{
  type BodyReadError, type Request, Get, MalformedBody, Other, Post, Stream,
}
import dream/http/response.{type Response, Response, create_text_response}
import dream/router.{
  type EmptyServices, type Router, route, route_stream, router,
}
import dream/servers/mist/handler.{create, handle_request}
import dream/servers/mist/sse.{
  type Action, type SSEConnection, stop_connection, upgrade_to_sse,
}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/types.{AssertionOk}
import dream_test/unit.{describe, group, it}
import fixtures/mist_connection.{closed_connection}
import gleam/bit_array.{to_string}
import gleam/bytes_tree.{to_bit_array}
import gleam/erlang/process.{
  type Selector, type Subject, new_subject, receive, send,
}
import gleam/http.{Trace}
import gleam/http/response.{get_header} as http_response
import gleam/option.{type Option, None}
import gleam/result.{all, unwrap}
import gleam/yielder.{to_list}
import mist.{type ResponseData, Bytes}

const max_body_size = 10

pub fn tests() -> TestSuite {
  describe("handler", [
    group("create", [
      it("returns a handler function with valid config", fn() {
        // Arrange
        let test_router = router.router()
        let max_body_size = 1024
        let template_context = context.AppContext(request_id: "")
        let services_instance = router.EmptyServices
        let update_context_function = fn(
          app_context: AppContext,
          _request_id: String,
        ) -> AppContext {
          app_context
        }

        // Handler function should be callable (it's a function)
        // We verify it's not Nil or causing a panic just by creating it

        // Act
        let _ =
          create(
            test_router,
            max_body_size,
            template_context,
            services_instance,
            update_context_function,
          )

        // Assert
        Ok(AssertionOk)
      }),
    ]),
    group("request body errors", [
      it("answers 413 when content-length is over the limit", fn() {
        // Arrange
        let request = declared_too_large_request()

        // Act
        let response = handle_request(request, test_handler())

        // Assert
        response.status
        |> should()
        |> be_equal(413)
        |> or_fail_with("A declared body above the limit should get 413")
      }),
      it("names the cause in the body of a 413", fn() {
        // Arrange
        let request = declared_too_large_request()

        // Act
        let response = handle_request(request, test_handler())

        // Assert
        response_text(response)
        |> should()
        |> be_equal("Request body too large")
        |> or_fail_with("A 413 should say why in plain text")
      }),
      it("answers 413 when a chunked body grows over the limit", fn() {
        // Arrange
        let request =
          chunked_request(<<"6\r\nhello \r\n5\r\nworld\r\n0\r\n\r\n">>)

        // Act
        let response = handle_request(request, test_handler())

        // Assert
        response.status
        |> should()
        |> be_equal(413)
        |> or_fail_with("A chunked body above the limit should get 413")
      }),
      it("runs the controller for a chunked body at the limit", fn() {
        // Arrange
        let request =
          chunked_request(<<"5\r\nhello\r\n5\r\nworld\r\n0\r\n\r\n">>)

        // Act
        let response = handle_request(request, test_handler())

        // Assert
        response.status
        |> should()
        |> be_equal(200)
        |> or_fail_with("A chunked body exactly at the limit should pass")
      }),
      it("answers 400 when a buffered body cannot be read", fn() {
        // Arrange
        let connection = closed_connection(<<"hello">>)
        let request =
          mist_connection.request(
            http.Post,
            "/buffered",
            [
              #("content-length", "10"),
            ],
            connection,
          )

        // Act
        let response = handle_request(request, test_handler())

        // Assert
        response.status
        |> should()
        |> be_equal(400)
        |> or_fail_with("A body that stops early should get 400")
      }),
      it("names the cause in the body of a 400", fn() {
        // Arrange
        let connection = closed_connection(<<"hello">>)
        let request =
          mist_connection.request(
            http.Post,
            "/buffered",
            [
              #("content-length", "10"),
            ],
            connection,
          )

        // Act
        let response = handle_request(request, test_handler())

        // Assert
        response_text(response)
        |> should()
        |> be_equal("Request body could not be read")
        |> or_fail_with("A 400 should say why in plain text")
      }),
      it("names the cause in the content-type of a 400", fn() {
        // Arrange
        let connection = closed_connection(<<"hello">>)
        let request =
          mist_connection.request(
            http.Post,
            "/buffered",
            [
              #("content-length", "10"),
            ],
            connection,
          )

        // Act
        let response = handle_request(request, test_handler())

        // Assert
        get_header(response, "content-type")
        |> should()
        |> be_equal(Ok("text/plain; charset=utf-8"))
        |> or_fail_with("A built-in answer should be plain text")
      }),
      it("answers 400 when a streamed body cannot be read", fn() {
        // Arrange
        let connection = closed_connection(<<>>)
        let request =
          mist_connection.request(
            http.Post,
            "/streaming",
            [
              #("content-length", "5"),
              #("expect", "100-continue"),
            ],
            connection,
          )

        // Act
        let response = handle_request(request, test_handler())

        // Assert
        response.status
        |> should()
        |> be_equal(400)
        |> or_fail_with(
          "A stream_route body that cannot be read should get 400",
        )
      }),
      it(
        "gives the controller one Error item when a streamed body breaks",
        fn() {
          // Arrange
          let storage = new_subject()
          let request = broken_upload_request()

          // Act
          let _response = handle_request(request, storing_handler(storage))
          let stored = receive(storage, 0)

          // Assert
          stored
          |> should()
          |> be_equal(Ok([Error(MalformedBody)]))
          |> or_fail_with("The stream should give one Error item, then end")
        },
      ),
      it(
        "answers with the controller response when a streamed body breaks",
        fn() {
          // Arrange
          let storage = new_subject()
          let request = broken_upload_request()

          // Act
          let response = handle_request(request, storing_handler(storage))

          // Assert
          response.status
          |> should()
          |> be_equal(422)
          |> or_fail_with("The controller owns the answer to a broken body")
        },
      ),
    ]),
    group("methods", [
      it("answers PURGE / with 405 when only GET / has a route", fn() {
        // Arrange
        let connection = closed_connection(<<>>)
        let request =
          mist_connection.request(http.Other("PURGE"), "/", [], connection)

        // Act
        let response = handle_request(request, method_handler())

        // Assert
        response.status
        |> should()
        |> be_equal(405)
        |> or_fail_with("PURGE / should not run the GET controller")
      }),
      it("answers TRACE / with 405 when only GET / has a route", fn() {
        // Arrange
        let connection = closed_connection(<<>>)
        let request = mist_connection.request(Trace, "/", [], connection)

        // Act
        let response = handle_request(request, method_handler())

        // Assert
        response.status
        |> should()
        |> be_equal(405)
        |> or_fail_with("TRACE / should not run the GET controller")
      }),
      it("runs the PURGE route for PURGE /cache", fn() {
        // Arrange
        let connection = closed_connection(<<>>)
        let request =
          mist_connection.request(http.Other("PURGE"), "/cache", [], connection)

        // Act
        let response = handle_request(request, method_handler())

        // Assert
        response.status
        |> should()
        |> be_equal(202)
        |> or_fail_with("PURGE /cache should run the PURGE controller")
      }),
    ]),
    group("deferred SSE upgrade", [
      it("sends the normal response when the status is not 200", fn() {
        // Arrange
        let connection = closed_connection(<<>>)
        let request =
          mist_connection.request(http.Get, "/events", [], connection)

        // Act
        let response = handle_request(request, test_handler())

        // Assert
        response.status
        |> should()
        |> be_equal(403)
        |> or_fail_with("A 403 from middleware should stop the SSE upgrade")
      }),
    ]),
  ])
}

// ============================================================================
// Requests and answers
// ============================================================================

/// A request that declares 100 bytes, over the limit of 10.
fn declared_too_large_request() {
  let connection = closed_connection(<<>>)
  mist_connection.request(
    http.Post,
    "/buffered",
    [
      #("content-length", "100"),
    ],
    connection,
  )
}

/// A chunked request to `/buffered`. Mist read all of `chunks` with the head.
fn chunked_request(chunks: BitArray) {
  let connection = closed_connection(chunks)
  mist_connection.request(
    http.Post,
    "/buffered",
    [
      #("transfer-encoding", "chunked"),
    ],
    connection,
  )
}

/// The text of a built-in answer, or "" when the body is not bytes.
fn response_text(response: http_response.Response(ResponseData)) -> String {
  case response.body {
    Bytes(tree) ->
      to_bit_array(tree)
      |> to_string()
      |> unwrap("")
    _ -> ""
  }
}

// ============================================================================
// Handler, router and controllers
// ============================================================================

fn test_handler() {
  create(
    test_router(),
    max_body_size,
    context.AppContext(request_id: ""),
    router.EmptyServices,
    keep_context,
  )
}

/// A handler with `GET /` and `PURGE /cache`. The PURGE controller answers
/// 202, so a test can tell it from the GET controller.
fn method_handler() {
  create(
    router()
      |> route(
        method: Get,
        path: "/",
        controller: ok_controller,
        middleware: [],
      )
      |> route(
        method: Other("PURGE"),
        path: "/cache",
        controller: purge_controller,
        middleware: [],
      ),
    max_body_size,
    context.AppContext(request_id: ""),
    router.EmptyServices,
    keep_context,
  )
}

fn purge_controller(_request: Request, _context, _services) -> Response {
  create_text_response(202, "purged")
}

/// A streamed upload that declares 10 bytes. The client sent 5 bytes and the
/// connection is closed, so the read of the rest fails.
fn broken_upload_request() {
  let connection = closed_connection(<<"hello">>)
  mist_connection.request(
    http.Post,
    "/upload",
    [
      #("content-length", "10"),
    ],
    connection,
  )
}

/// A handler whose upload controller reads every item of the stream, sends
/// the items to `storage`, and answers 422 when an item is an `Error`.
fn storing_handler(storage: Subject(List(Result(BitArray, BodyReadError)))) {
  create(
    router()
      |> route_stream(
        method: Post,
        path: "/upload",
        controller: store_upload,
        middleware: [],
      ),
    max_body_size,
    context.AppContext(request_id: ""),
    storage,
    keep_context,
  )
}

fn store_upload(
  request: Request,
  _context: AppContext,
  storage: Subject(List(Result(BitArray, BodyReadError))),
) -> Response {
  case request.body {
    Stream(chunks) -> store_items(to_list(chunks), storage)
    _ -> create_text_response(500, "expected a stream")
  }
}

fn store_items(
  items: List(Result(BitArray, BodyReadError)),
  storage: Subject(List(Result(BitArray, BodyReadError))),
) -> Response {
  send(storage, items)
  case all(items) {
    Ok(_chunks) -> create_text_response(200, "stored")
    Error(MalformedBody) -> create_text_response(422, "the upload broke")
  }
}

fn keep_context(app_context: AppContext, _request_id: String) -> AppContext {
  app_context
}

fn test_router() -> Router(AppContext, EmptyServices) {
  router()
  |> route(
    method: Post,
    path: "/buffered",
    controller: ok_controller,
    middleware: [],
  )
  |> route_stream(
    method: Post,
    path: "/streaming",
    controller: ok_controller,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/events",
    controller: events_controller,
    middleware: [forbid_middleware],
  )
}

fn ok_controller(_request: Request, _context, _services) -> Response {
  create_text_response(200, "ok")
}

fn events_controller(request: Request, _context, _services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: Nil,
    on_init: init_events,
    on_message: handle_event,
  )
}

fn init_events(
  _subject: Subject(Nil),
  _dependencies: Nil,
) -> #(Nil, Option(Selector(Nil))) {
  #(Nil, None)
}

fn handle_event(
  _state: Nil,
  _message: Nil,
  _connection: SSEConnection,
  _dependencies: Nil,
) -> Action(Nil, Nil) {
  stop_connection()
}

/// Runs the controller, then turns its answer into a 403.
fn forbid_middleware(
  request: Request,
  app_context: AppContext,
  services: EmptyServices,
  next: fn(Request, AppContext, EmptyServices) -> Response,
) -> Response {
  let response = next(request, app_context, services)
  Response(..response, status: 403)
}
