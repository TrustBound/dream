//// Tests for the snippets shown in docs/reference/streaming-api.md.

import dream/dream.{get_max_body_size, route_request}
import dream/http/header.{Header}
import dream/http/request.{type Request, Get, Post, Put, Request}
import dream/http/response.{type Response, Bytes, Stream, Text}
import dream/router.{route}
import dream/servers/mist/server.{bind, router, server, start_with_handle, stop}
import dream/servers/mist/sse.{
  type Action, create_continuation, handle_event, set_event_id, set_event_name,
  set_event_retry,
}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import fixtures/request.{
  create_request, create_streaming_request,
  create_streaming_request_from_strings,
} as _
import gleam/bit_array.{byte_size, concat}
import gleam/function.{identity}
import gleam/option.{Some}
import gleam/result
import gleam/yielder.{empty, filter_map, from_list, length, map, range, to_list}
import matchers/extract_body_text.{extract_body_text}
import matchers/extract_response_status.{extract_response_status}
import snippets/streaming_api_responses.{
  create_buffered_report, create_streamed_report, download,
}
import snippets/streaming_api_routing.{
  create_large_payload_server, create_router, end_outgoing_chunks_with_newline,
  replace_file, uppercase_incoming,
}
import snippets/streaming_api_signatures.{
  continue_connection, event_id, event_name, event_retry, max_body_size,
  send_event, sse_response, stream_response, stream_route,
}
import snippets/streaming_api_sse.{handle_events}
import snippets/streaming_api_types.{
  create_csv_export_response, create_upload_request, describe_body,
  describe_request_body,
}
import snippets/streaming_api_yielder.{
  count_total_bytes, create_csv_stream, remove_empty_chunks, take_first_chunks,
  uppercase_stream,
}

pub fn tests() -> TestSuite {
  describe("streaming api snippets", [
    types_tests(),
    signatures_tests(),
    responses_tests(),
    yielder_tests(),
    routing_tests(),
    sse_tests(),
  ])
}

// ============================================================================
// Types
// ============================================================================

fn types_tests() -> UnitNode {
  group("types", [
    it("create_upload_request holds the chunks in a Stream body", fn() {
      // Arrange
      let chunks = from_list([Ok(<<"ab":utf8>>), Ok(<<"c":utf8>>)])

      // Act
      let request = create_upload_request(chunks)

      // Assert
      request_stream_body(request)
      |> should()
      |> be_equal(<<"abc":utf8>>)
      |> or_fail_with("stream should hold 'abc'")
    }),
    it("describe_body names a Text body", fn() {
      // Act
      let description = describe_body(Text("hello"))

      // Assert
      description
      |> should()
      |> be_equal("buffered text")
      |> or_fail_with("Text should be 'buffered text'")
    }),
    it("describe_body names a Bytes body", fn() {
      // Act
      let description = describe_body(Bytes(<<1>>))

      // Assert
      description
      |> should()
      |> be_equal("buffered bytes")
      |> or_fail_with("Bytes should be 'buffered bytes'")
    }),
    it("describe_body names a Stream body", fn() {
      // Act
      let description = describe_body(Stream(empty()))

      // Assert
      description
      |> should()
      |> be_equal("stream")
      |> or_fail_with("Stream should be 'stream'")
    }),
    it("describe_request_body names a Text body", fn() {
      // Act
      let description = describe_request_body(request.Text("hello"))

      // Assert
      description
      |> should()
      |> be_equal("buffered text")
      |> or_fail_with("Text should be 'buffered text'")
    }),
    it("describe_request_body names a Bytes body", fn() {
      // Act
      let description = describe_request_body(request.Bytes(<<0xFF>>))

      // Assert
      description
      |> should()
      |> be_equal("buffered bytes")
      |> or_fail_with("Bytes should be 'buffered bytes'")
    }),
    it("describe_request_body names a Stream body", fn() {
      // Act
      let description = describe_request_body(request.Stream(empty()))

      // Assert
      description
      |> should()
      |> be_equal("stream")
      |> or_fail_with("Stream should be 'stream'")
    }),
    it("create_csv_export_response streams the rows", fn() {
      // Arrange
      let rows = from_list([<<"a,b\n":utf8>>, <<"1,2\n":utf8>>])

      // Act
      let response = create_csv_export_response(rows)

      // Assert
      stream_body(response)
      |> should()
      |> be_equal(<<"a,b\n1,2\n":utf8>>)
      |> or_fail_with("response should stream the rows")
    }),
  ])
}

// ============================================================================
// Signatures
// ============================================================================

fn signatures_tests() -> UnitNode {
  group("signatures", [
    it("create_stream_response sets the content type", fn() {
      // Arrange
      let stream = from_list([<<"a":utf8>>])

      // Act
      let response = stream_response(200, stream, "text/csv")

      // Assert
      response.content_type
      |> should()
      |> be_equal(Some("text/csv"))
      |> or_fail_with("content type should be text/csv")
    }),
    it("create_sse_response sets the content type", fn() {
      // Arrange
      let stream = from_list([<<"data: a\n\n":utf8>>])

      // Act
      let response = sse_response(200, stream, "text/event-stream")

      // Assert
      response.content_type
      |> should()
      |> be_equal(Some("text/event-stream"))
      |> or_fail_with("content type should be text/event-stream")
    }),
    it("upgrade_to_sse is sse.upgrade_to_sse", fn() {
      // Act
      let same = streaming_api_signatures.upgrade_to_sse == sse.upgrade_to_sse

      // Assert
      same
      |> should()
      |> be_equal(True)
      |> or_fail_with("constant should hold sse.upgrade_to_sse")
    }),
    it("handle_event is sse.handle_event", fn() {
      // Act
      let same = send_event == handle_event

      // Assert
      same
      |> should()
      |> be_equal(True)
      |> or_fail_with("constant should hold sse.handle_event")
    }),
    it("event builds the same event as sse.event", fn() {
      // Act
      let event = streaming_api_signatures.event("hello")

      // Assert
      event
      |> should()
      |> be_equal(sse.event("hello"))
      |> or_fail_with("event should equal sse.event")
    }),
    it("set_event_name builds the same event as sse.set_event_name", fn() {
      // Act
      let event = event_name(sse.event("a"), "tick")

      // Assert
      event
      |> should()
      |> be_equal(set_event_name(sse.event("a"), "tick"))
      |> or_fail_with("set_event_name should equal sse.set_event_name")
    }),
    it("set_event_id builds the same event as sse.set_event_id", fn() {
      // Act
      let event = event_id(sse.event("a"), "7")

      // Assert
      event
      |> should()
      |> be_equal(set_event_id(sse.event("a"), "7"))
      |> or_fail_with("set_event_id should equal sse.set_event_id")
    }),
    it("set_event_retry builds the same event as sse.set_event_retry", fn() {
      // Act
      let event = event_retry(sse.event("a"), 5000)

      // Assert
      event
      |> should()
      |> be_equal(set_event_retry(sse.event("a"), 5000))
      |> or_fail_with("set_event_retry should equal sse.set_event_retry")
    }),
    it("create_continuation builds the same action", fn() {
      // Act
      let action: Action(Int, String) = continue_connection(1)

      // Assert
      action
      |> should()
      |> be_equal(create_continuation(1))
      |> or_fail_with("create_continuation should equal sse version")
    }),
    it("stop_connection builds the same action", fn() {
      // Act
      let action: Action(Int, String) =
        streaming_api_signatures.stop_connection()

      // Assert
      action
      |> should()
      |> be_equal(sse.stop_connection())
      |> or_fail_with("stop_connection should equal sse version")
    }),
    it("route_stream adds a route that gets the stream", fn() {
      // Arrange
      let app_router =
        stream_route(
          router.router(),
          Post,
          "/upload",
          streaming_api_routing.upload,
          [],
        )
      let request =
        create_streaming_request_from_strings(Post, "/upload", ["ab", "cd"])

      // Act
      let response = route_request(app_router, request, Nil, Nil)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> be_equal("Received 4 bytes")
      |> or_fail_with("upload should receive 4 bytes")
    }),
    it("route adds a buffered route", fn() {
      // Arrange
      let app_router =
        streaming_api_signatures.route(
          router.router(),
          Get,
          "/report",
          replace_file,
          [],
        )
      let request = create_request(Get, "/report")

      // Act
      let response = route_request(app_router, request, Nil, Nil)

      // Assert
      response
      |> should()
      |> extract_response_status()
      |> be_equal(200)
      |> or_fail_with("route should answer 200")
    }),
    it("set_max_body_size sets the limit", fn() {
      // Act
      let app = max_body_size(server(), 5000)

      // Assert
      get_max_body_size(app)
      |> should()
      |> be_equal(5000)
      |> or_fail_with("max body size should be 5000")
    }),
  ])
}

// ============================================================================
// Responses
// ============================================================================

fn responses_tests() -> UnitNode {
  group("responses", [
    it("download streams 1000 bytes", fn() {
      // Arrange
      let request = create_request(Get, "/download")

      // Act
      let response = download(request, Nil, Nil)

      // Assert
      byte_size(stream_body(response))
      |> should()
      |> be_equal(1000)
      |> or_fail_with("download should stream 1000 bytes")
    }),
    it("create_buffered_report holds every line", fn() {
      // Act
      let response = create_buffered_report(2)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> be_equal("report line\nreport line\n")
      |> or_fail_with("buffered report should hold two lines")
    }),
    it("create_streamed_report streams every line", fn() {
      // Act
      let response = create_streamed_report(2)

      // Assert
      stream_body(response)
      |> should()
      |> be_equal(<<"report line\nreport line\n":utf8>>)
      |> or_fail_with("streamed report should stream two lines")
    }),
    it("upload counts the bytes of a valid stream", fn() {
      // Arrange
      let request =
        create_streaming_request_from_strings(Post, "/upload", ["ab", "cde"])

      // Act
      let response = streaming_api_responses.upload(request, Nil, Nil)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> be_equal("Processed 5 bytes")
      |> or_fail_with("upload should process 5 bytes")
    }),
    it("upload returns 422 for a chunk that is not UTF-8", fn() {
      // Arrange
      let stream = from_list([<<"ab":utf8>>, <<255>>])
      let request = create_streaming_request(Post, "/upload", stream)

      // Act
      let response = streaming_api_responses.upload(request, Nil, Nil)

      // Assert
      response
      |> should()
      |> extract_response_status()
      |> be_equal(422)
      |> or_fail_with("upload should return 422")
    }),
    it("upload returns 400 without a stream", fn() {
      // Arrange
      let request = create_request(Post, "/upload")

      // Act
      let response = streaming_api_responses.upload(request, Nil, Nil)

      // Assert
      response
      |> should()
      |> extract_response_status()
      |> be_equal(400)
      |> or_fail_with("upload should return 400")
    }),
  ])
}

// ============================================================================
// Yielder operations
// ============================================================================

fn yielder_tests() -> UnitNode {
  group("yielder operations", [
    it("uppercase_stream uppercases every chunk", fn() {
      // Arrange
      let stream = from_list([<<"ab":utf8>>, <<"c":utf8>>])

      // Act
      let result = uppercase_stream(stream)

      // Assert
      concat(to_list(result))
      |> should()
      |> be_equal(<<"ABC":utf8>>)
      |> or_fail_with("stream should be 'ABC'")
    }),
    it("uppercase_stream keeps a character split across two chunks", fn() {
      // Arrange
      let stream = from_list([<<"a":utf8, 0xC3>>, <<0xA9, "b":utf8>>])

      // Act
      let result = uppercase_stream(stream)

      // Assert
      concat(to_list(result))
      |> should()
      |> be_equal(<<"AéB":utf8>>)
      |> or_fail_with("stream should be 'AéB' with every byte kept")
    }),
    it("remove_empty_chunks drops empty chunks", fn() {
      // Arrange
      let stream = from_list([<<"a":utf8>>, <<>>, <<"b":utf8>>])

      // Act
      let result = remove_empty_chunks(stream)

      // Assert
      to_list(result)
      |> should()
      |> be_equal([<<"a":utf8>>, <<"b":utf8>>])
      |> or_fail_with("only non-empty chunks should stay")
    }),
    it("count_total_bytes adds the chunk sizes", fn() {
      // Arrange
      let stream = from_list([<<"ab":utf8>>, <<"cde":utf8>>])

      // Act
      let total = count_total_bytes(stream)

      // Assert
      total
      |> should()
      |> be_equal(5)
      |> or_fail_with("total should be 5")
    }),
    it("take_first_chunks keeps 100 chunks", fn() {
      // Arrange
      let stream = range(1, 150) |> map(fn(_n) { <<1>> })

      // Act
      let result = take_first_chunks(stream)

      // Assert
      length(result)
      |> should()
      |> be_equal(100)
      |> or_fail_with("100 chunks should stay")
    }),
    it("create_csv_stream puts the header first", fn() {
      // Act
      let result = create_csv_stream(["Ada", "Bo"])

      // Assert
      concat(to_list(result))
      |> should()
      |> be_equal(<<"name\nAda\nBo\n":utf8>>)
      |> or_fail_with("CSV should be header then rows")
    }),
  ])
}

// ============================================================================
// Routing and middleware
// ============================================================================

fn routing_tests() -> UnitNode {
  group("routing", [
    it("POST /upload receives the stream", fn() {
      // Arrange
      let request =
        create_streaming_request_from_strings(Post, "/upload", [
          "abc",
        ])

      // Act
      let response = route_request(create_router(), request, Nil, Nil)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> be_equal("Received 3 bytes")
      |> or_fail_with("upload should receive 3 bytes")
    }),
    it("PUT /files/:id without an API key returns 401", fn() {
      // Arrange
      let request =
        create_streaming_request_from_strings(Put, "/files/7", [
          "abc",
        ])

      // Act
      let response = route_request(create_router(), request, Nil, Nil)

      // Assert
      response
      |> should()
      |> extract_response_status()
      |> be_equal(401)
      |> or_fail_with("missing API key should return 401")
    }),
    it("PUT /files/:id with an API key replaces the file", fn() {
      // Arrange
      let request =
        Request(
          ..create_streaming_request_from_strings(Put, "/files/7", [
            "abc",
          ]),
          headers: [Header("X-Api-Key", "secret")],
        )

      // Act
      let response = route_request(create_router(), request, Nil, Nil)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> be_equal("File replaced")
      |> or_fail_with("API key should let the request through")
    }),
    it("uppercase_incoming uppercases the request stream", fn() {
      // Arrange
      let request =
        create_streaming_request_from_strings(Post, "/upload", ["ab", "c"])

      // Act
      let response = uppercase_incoming(request, Nil, Nil, echo_request_stream)

      // Assert
      stream_body(response)
      |> should()
      |> be_equal(<<"ABC":utf8>>)
      |> or_fail_with("next should get 'ABC'")
    }),
    it("uppercase_incoming keeps a character split across two chunks", fn() {
      // Arrange
      let chunks = from_list([<<"a":utf8, 0xC3>>, <<0xA9, "b":utf8>>])
      let request = create_streaming_request(Post, "/upload", chunks)

      // Act
      let response = uppercase_incoming(request, Nil, Nil, echo_request_stream)

      // Assert
      stream_body(response)
      |> should()
      |> be_equal(<<"AéB":utf8>>)
      |> or_fail_with("next should get 'AéB' with every byte kept")
    }),
    it("end_outgoing_chunks_with_newline ends each chunk with a newline", fn() {
      // Arrange
      let request =
        create_streaming_request_from_strings(Post, "/upload", ["a", "b"])

      // Act
      let response =
        end_outgoing_chunks_with_newline(request, Nil, Nil, echo_request_stream)

      // Assert
      stream_body(response)
      |> should()
      |> be_equal(<<"a\nb\n":utf8>>)
      |> or_fail_with("response should stream 'a\\nb\\n'")
    }),
    it("create_large_payload_server sets a 100MB limit", fn() {
      // Act
      let app = create_large_payload_server()

      // Assert
      get_max_body_size(app)
      |> should()
      |> be_equal(100_000_000)
      |> or_fail_with("limit should be 100_000_000")
    }),
  ])
}

// ============================================================================
// Server-Sent Events
// ============================================================================

fn sse_tests() -> UnitNode {
  group("server-sent events", [
    it("handle_events sends two tick events", fn() {
      // Arrange
      let app_router =
        router.router()
        |> route(
          method: Get,
          path: "/events",
          controller: handle_events,
          middleware: [],
        )

      // Act
      let body = request_events(app_router, free_port())

      // Assert
      body
      |> should()
      |> be_equal(Ok(
        "retry: 5000\nid: 0\nevent: tick\ndata: {\"count\": 0}\n\n"
        <> "retry: 5000\nid: 1\nevent: tick\ndata: {\"count\": 1}\n\n",
      ))
      |> or_fail_with("handle_events should send two tick events")
    }),
  ])
}

// ============================================================================
// Helpers
// ============================================================================

fn stream_body(response: Response) -> BitArray {
  case response.body {
    Stream(stream) -> stream |> to_list |> concat
    _other -> <<>>
  }
}

fn request_stream_body(request: Request) -> BitArray {
  case request.body {
    request.Stream(stream) ->
      stream
      |> to_list
      |> result.all
      |> result.map(concat)
      |> result.unwrap(<<"broken stream":utf8>>)
    _other -> <<>>
  }
}

fn echo_request_stream(request: Request, _context, _services) -> Response {
  case request.body {
    request.Stream(stream) ->
      response.create_stream_response(
        200,
        filter_map(stream, identity),
        "text/plain",
      )
    _other -> response.create_text_response(400, "Expected a streaming body")
  }
}

/// Starts a server, sends GET /events, and returns the response body once it
/// holds two complete events.
fn request_events(app_router, port: Int) -> Result(String, String) {
  let started =
    server()
    |> router(app_router)
    |> bind("127.0.0.1")
    |> start_with_handle(port)
  case started {
    Ok(handle) -> {
      let body =
        read_events(
          port,
          <<"GET /events HTTP/1.1\r\nHost: localhost\r\n\r\n":utf8>>,
          2,
          2000,
        )
      stop(handle)
      body
    }
    Error(_start_error) -> Error("server did not start")
  }
}

@external(erlang, "port_ffi", "free_port")
fn free_port() -> Int

@external(erlang, "streaming_api_sse_ffi", "read_events")
fn read_events(
  port: Int,
  request: BitArray,
  event_count: Int,
  timeout: Int,
) -> Result(String, String)
