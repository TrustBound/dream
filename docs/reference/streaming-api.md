# Streaming API Reference

Complete API reference for Dream's streaming functionality.

## Types

Each example below builds or matches a type with every field or variant
named, so it shows the whole type.

### Request <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_types.gleam#L17-L38"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_upload_request(
  chunks: Yielder(Result(BitArray, BodyReadError)),
) -> Request {
  Request(
    method: Post,
    protocol: Http,
    version: Http1,
    path: "/upload",
    query: "",
    params: [],
    host: None,
    port: None,
    remote_address: None,
    // A streaming route gets the request body as a stream of chunks. Each
    // item is Ok(chunk), or Error when the connection broke.
    body: request.Stream(chunks),
    headers: [],
    cookies: [],
    content_type: Some("application/octet-stream"),
    content_length: None,
  )
}
```

**Fields:**
- `body`: Request body as a `RequestBody` (see below)

**Usage:**
- Regular routes: `body` is `Text(String)` for a UTF-8 body, or
  `Bytes(BitArray)` with the exact bytes for any other body. An empty body
  is `Text("")`.
- Streaming routes: `body` is
  `Stream(Yielder(Result(BitArray, BodyReadError)))`. Each item is
  `Ok(chunk)`, or one `Error(MalformedBody)` when a read from the connection
  fails. The stream ends after the `Error` item.

### RequestBody <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_types.gleam#L63-L72"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn describe_request_body(body: RequestBody) -> String {
  case body {
    // A normal route, body is valid UTF-8: JSON, form data, plain text
    request.Text(_text) -> "buffered text"
    // A normal route, body is not valid UTF-8: images, PDFs
    request.Bytes(_bytes) -> "buffered bytes"
    // A stream_route: uploads read chunk by chunk
    request.Stream(_chunks) -> "stream"
  }
}
```

`RequestBody` and `ResponseBody` use the same constructor names, so a
module that imports both qualifies one of them, as in `request.Text`.
`get_body_as_string` returns `Error(InvalidUtf8)` for invalid text and
`Error(ReadFailed(reason))` if the body stream fails.

### ResponseBody <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_types.gleam#L40-L51"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn describe_body(body: ResponseBody) -> String {
  case body {
    // Buffered text: JSON, HTML, plain text
    Text(_text) -> "buffered text"
    // Buffered binary: images, PDFs
    Bytes(_bytes) -> "buffered bytes"
    // Streaming: large files, real-time data, CSV exports
    File(_) -> "File on disk"
    Upgrade(_) -> "Protocol upgrade"
    Stream(_chunks) -> "stream"
  }
}
```

**Usage:**
- `Text(...)`: Most responses (JSON, HTML, plain text)
- `Bytes(...)`: Binary data already in memory
- `File(path)` sends a whole file from a trusted local path.
- `Stream(...)`: Large files, real-time data, CSV exports

### Response <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_types.gleam#L53-L61"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_csv_export_response(rows: Yielder(BitArray)) -> Response {
  Response(
    status: 200,
    body: Stream(rows),
    headers: [Header("Content-Type", "text/csv")],
    cookies: [],
    content_type: Some("text/csv"),
  )
}
```

## Response Builders

### create_stream_response <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_signatures.gleam#L23-L24"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub const stream_response: fn(Int, Yielder(BitArray), String) -> Response =
  create_stream_response
```

Create a streaming response. The arguments are the status, the stream and
the content type.

**Parameters:**
- `status`: HTTP status code (use `status.ok`, `status.created`, etc.)
- `stream`: Yielder that generates BitArray chunks
- `content_type`: MIME type (e.g., `"text/csv"`, `"application/octet-stream"`)

**Returns:** Response with Stream body and Transfer-Encoding: chunked

#### Stream a download <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_responses.gleam#L22-L53"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn download(_request: Request, _context, _services) -> Response {
  let stream =
    range(1, 1000)
    |> yielder.map(int_to_byte)

  create_stream_response(ok, stream, "application/octet-stream")
}

pub fn create_buffered_report(line_count: Int) -> Response {
  // Builds the whole report in memory before the response is sent
  let report = string.repeat("report line\n", line_count)
  create_text_response(ok, report)
}

pub fn create_streamed_report(line_count: Int) -> Response {
  // Builds each line only when the client is ready for it
  let stream =
    yielder.repeat(<<"report line\n":utf8>>)
    |> take(line_count)
  create_stream_response(ok, stream, "text/plain")
}

pub fn upload(request: Request, _context, _services) -> Response {
  case request.body {
    Stream(stream) -> respond_to_upload(stream)
    _ -> create_text_response(bad_request, "Expected streaming upload")
  }
}

fn int_to_byte(number: Int) -> BitArray {
  <<number:8>>
}
```

### create_sse_response (deprecated)

> **Deprecated.** This function uses chunked transfer encoding which stalls
> after a few events. Use `upgrade_to_sse` from `dream/servers/mist/sse`
> instead. See the [SSE guide](../guides/sse.md).

#### create_sse_response signature <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_signatures.gleam#L26-L27"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub const sse_response: fn(Int, Yielder(BitArray), String) -> Response =
  create_sse_response
```

### Server-Sent Events (SSE)

For full SSE documentation, see the [SSE guide](../guides/sse.md).

#### upgrade_to_sse <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_signatures.gleam#L29-L34"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub const upgrade_to_sse: fn(
  Request,
  deps,
  fn(Subject(message), deps) -> #(state, Option(Selector(message))),
  fn(state, message, SSEConnection, deps) -> Action(state, message),
) -> Response = sse.upgrade_to_sse
```

Upgrade an HTTP request to a Server-Sent Events connection backed by a
dedicated OTP actor. Import it from `dream/servers/mist/sse`.

**Parameters:**
- `request`: The incoming HTTP request
- `dependencies`: Application dependencies passed to all handlers
- `on_init`: Called once when the actor starts. Receives the actor's
  `Subject(message)` for external message sending. Returns initial state
  and an optional selector. The actor always receives messages sent to the
  subject. With `Some(selector)`, it also receives the messages that the
  selector selects.
- `on_message`: Called for each message. Returns the next action.

#### Send tick events <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_sse.gleam#L17-L49"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub type Message {
  Tick
}

pub fn handle_events(request: Request, _context, _services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: Nil,
    on_init: fn(subject, _dependencies) {
      send(subject, Tick)
      send(subject, Tick)
      #(0, None)
    },
    on_message: fn(count, _message, connection, _dependencies) {
      send_tick(connection, count)
    },
  )
}

pub fn create_tick_event(count: Int) -> Event {
  let count_text = to_string(count)
  event("{\"count\": " <> count_text <> "}")
  |> set_event_name("tick")
  |> set_event_id(count_text)
  |> set_event_retry(5000)
}

fn send_tick(connection: SSEConnection, count: Int) -> Action(Int, Message) {
  case handle_event(connection, create_tick_event(count)) {
    Ok(Nil) -> create_continuation(count + 1)
    Error(EventWriteFailed) -> stop_connection()
  }
}
```

`on_init` puts two `Tick` messages in the actor's mailbox. Each `Tick` sends
one event and keeps the connection open. If an event cannot be sent because
the client has gone, the actor stops.

#### handle_event <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_signatures.gleam#L36-L37"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub const send_event: fn(SSEConnection, Event) -> Result(Nil, EventError) =
  handle_event
```

Send an SSE event to the client.

#### event / set_event_name / set_event_id / set_event_retry <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_signatures.gleam#L39-L45"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub const event: fn(String) -> Event = sse.event

pub const event_name: fn(Event, String) -> Event = set_event_name

pub const event_id: fn(Event, String) -> Event = set_event_id

pub const event_retry: fn(Event, Int) -> Event = set_event_retry
```

Build structured SSE events. Only `event(data)` is required.

#### Build a tick event <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_sse.gleam#L36-L42"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_tick_event(count: Int) -> Event {
  let count_text = to_string(count)
  event("{\"count\": " <> count_text <> "}")
  |> set_event_name("tick")
  |> set_event_id(count_text)
  |> set_event_retry(5000)
}
```

#### create_continuation / stop_connection <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_signatures.gleam#L47-L53"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub const continue_connection: fn(state) -> Action(state, message) =
  create_continuation

pub const continue_connection_with_selector: fn(state, Selector(message)) ->
  Action(state, message) = create_continuation_with_selector

pub const stop_connection: fn() -> Action(state, message) = sse.stop_connection
```

Control the SSE actor loop. `create_continuation` keeps the actor alive,
`stop_connection` shuts it down.

## Router Functions

### route_stream <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_signatures.gleam#L55-L64"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub const stream_route: fn(
  Router(context, services),
  Method,
  String,
  fn(Request, context, services) -> Response,
  List(
    fn(Request, context, services, fn(Request, context, services) -> Response) ->
      Response,
  ),
) -> Router(context, services) = route_stream
```

Add a streaming route to the router for any HTTP method. The arguments are
the router, then `method:`, `path:`, `controller:` and `middleware:`.

Registers a route that receives the request body as a stream of `Result` items
instead of a buffered `Text` or `Bytes` body. Use for large file uploads (> 10MB), proxying
external APIs, or any case where you want to process the request body in chunks.

**Parameters:**
- `method`: HTTP method (Post, Put, Patch, etc.)
- `path`: URL path (can include parameters like `"/upload/:id"`)
- `controller`: Controller function to handle the request
- `middleware`: List of middleware functions to run (can transform stream)

**Behavior:**
- `request.body` is `Stream(Yielder(Result(BitArray, BodyReadError)))`
- A read that fails gives one `Error(MalformedBody)` item, and then the
  stream ends
- Body is not buffered - processed as chunks arrive
- Memory usage stays constant regardless of upload size

#### Add streaming routes <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_routing.gleam#L22-L36"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_router() -> Router(context, services) {
  router()
  |> route_stream(
    method: Post,
    path: "/upload",
    controller: upload,
    middleware: [],
  )
  |> route_stream(
    method: Put,
    path: "/files/:id",
    controller: replace_file,
    middleware: [require_api_key],
  )
}
```

`upload` and `replace_file` are controllers, and `require_api_key` is a
middleware function in the same module.

### route <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_signatures.gleam#L67-L77"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  Router(context, services),
  Method,
  String,
  fn(Request, context, services) -> Response,
  List(
    fn(Request, context, services, fn(Request, context, services) -> Response) ->
      Response,
  ),
) -> Router(context, services) = router.route

pub const max_body_size: fn(
```

Add a regular buffered route to the router. It takes the same arguments as
`route_stream`.

For streaming routes, use `route_stream()` instead.

## Yielder Operations

Common operations on streaming data:

### Transform Chunks <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_yielder.gleam#L10-L58"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn uppercase_stream(stream: Yielder(BitArray)) -> Yielder(BitArray) {
  stream
  |> map(uppercase_chunk)
}

pub fn remove_empty_chunks(stream: Yielder(BitArray)) -> Yielder(BitArray) {
  stream
  |> filter(is_non_empty_chunk)
}

pub fn count_total_bytes(stream: Yielder(BitArray)) -> Int {
  stream
  |> fold(0, add_chunk_size)
}

pub fn take_first_chunks(stream: Yielder(BitArray)) -> Yielder(BitArray) {
  stream
  |> take(100)
}

pub fn create_csv_stream(names: List(String)) -> Yielder(BitArray) {
  let header = single(<<"name\n":utf8>>)
  let rows =
    from_list(names)
    |> map(to_csv_row)

  append(header, rows)
}

fn uppercase_chunk(chunk: BitArray) -> BitArray {
  uppercase_bytes(chunk, <<>>)
}

fn uppercase_bytes(remaining: BitArray, uppercased: BitArray) -> BitArray {
  case remaining {
    <<byte, rest:bytes>> ->
      uppercase_bytes(rest, <<uppercased:bits, uppercase_byte(byte)>>)
    _ -> uppercased
  }
}

// Only the ASCII letters a to z change. Every byte of a multi-byte UTF-8
// character is 128 or more, so a character split across two chunks is kept.
fn uppercase_byte(byte: Int) -> Int {
  case is_lowercase_ascii(byte) {
    True -> byte - 32
    False -> byte
  }
}
```

### Filter Chunks <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_yielder.gleam#L15-L62"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn remove_empty_chunks(stream: Yielder(BitArray)) -> Yielder(BitArray) {
  stream
  |> filter(is_non_empty_chunk)
}

pub fn count_total_bytes(stream: Yielder(BitArray)) -> Int {
  stream
  |> fold(0, add_chunk_size)
}

pub fn take_first_chunks(stream: Yielder(BitArray)) -> Yielder(BitArray) {
  stream
  |> take(100)
}

pub fn create_csv_stream(names: List(String)) -> Yielder(BitArray) {
  let header = single(<<"name\n":utf8>>)
  let rows =
    from_list(names)
    |> map(to_csv_row)

  append(header, rows)
}

fn uppercase_chunk(chunk: BitArray) -> BitArray {
  uppercase_bytes(chunk, <<>>)
}

fn uppercase_bytes(remaining: BitArray, uppercased: BitArray) -> BitArray {
  case remaining {
    <<byte, rest:bytes>> ->
      uppercase_bytes(rest, <<uppercased:bits, uppercase_byte(byte)>>)
    _ -> uppercased
  }
}

// Only the ASCII letters a to z change. Every byte of a multi-byte UTF-8
// character is 128 or more, so a character split across two chunks is kept.
fn uppercase_byte(byte: Int) -> Int {
  case is_lowercase_ascii(byte) {
    True -> byte - 32
    False -> byte
  }
}

fn is_non_empty_chunk(chunk: BitArray) -> Bool {
  byte_size(chunk) > 0
}
```

### Fold/Reduce <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_yielder.gleam#L20-L66"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn count_total_bytes(stream: Yielder(BitArray)) -> Int {
  stream
  |> fold(0, add_chunk_size)
}

pub fn take_first_chunks(stream: Yielder(BitArray)) -> Yielder(BitArray) {
  stream
  |> take(100)
}

pub fn create_csv_stream(names: List(String)) -> Yielder(BitArray) {
  let header = single(<<"name\n":utf8>>)
  let rows =
    from_list(names)
    |> map(to_csv_row)

  append(header, rows)
}

fn uppercase_chunk(chunk: BitArray) -> BitArray {
  uppercase_bytes(chunk, <<>>)
}

fn uppercase_bytes(remaining: BitArray, uppercased: BitArray) -> BitArray {
  case remaining {
    <<byte, rest:bytes>> ->
      uppercase_bytes(rest, <<uppercased:bits, uppercase_byte(byte)>>)
    _ -> uppercased
  }
}

// Only the ASCII letters a to z change. Every byte of a multi-byte UTF-8
// character is 128 or more, so a character split across two chunks is kept.
fn uppercase_byte(byte: Int) -> Int {
  case is_lowercase_ascii(byte) {
    True -> byte - 32
    False -> byte
  }
}

fn is_non_empty_chunk(chunk: BitArray) -> Bool {
  byte_size(chunk) > 0
}

fn add_chunk_size(total: Int, chunk: BitArray) -> Int {
  total + byte_size(chunk)
}
```

### Take Limited <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_yielder.gleam#L25-L28"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn take_first_chunks(stream: Yielder(BitArray)) -> Yielder(BitArray) {
  stream
  |> take(100)
}
```

### Chain Streams <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_yielder.gleam#L30-L70"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_csv_stream(names: List(String)) -> Yielder(BitArray) {
  let header = single(<<"name\n":utf8>>)
  let rows =
    from_list(names)
    |> map(to_csv_row)

  append(header, rows)
}

fn uppercase_chunk(chunk: BitArray) -> BitArray {
  uppercase_bytes(chunk, <<>>)
}

fn uppercase_bytes(remaining: BitArray, uppercased: BitArray) -> BitArray {
  case remaining {
    <<byte, rest:bytes>> ->
      uppercase_bytes(rest, <<uppercased:bits, uppercase_byte(byte)>>)
    _ -> uppercased
  }
}

// Only the ASCII letters a to z change. Every byte of a multi-byte UTF-8
// character is 128 or more, so a character split across two chunks is kept.
fn uppercase_byte(byte: Int) -> Int {
  case is_lowercase_ascii(byte) {
    True -> byte - 32
    False -> byte
  }
}

fn is_non_empty_chunk(chunk: BitArray) -> Bool {
  byte_size(chunk) > 0
}

fn add_chunk_size(total: Int, chunk: BitArray) -> Int {
  total + byte_size(chunk)
}

fn to_csv_row(name: String) -> BitArray {
  from_string(name <> "\n")
}
```

## Server Configuration

### set_max_body_size <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_signatures.gleam#L77-L81"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub const max_body_size: fn(
  Dream(Builder(Connection, ResponseData), context, services, router_state),
  Int,
) -> Dream(Builder(Connection, ResponseData), context, services, router_state) =
  set_max_body_size
```

Set maximum buffered body size in bytes. Import it from
`dream/servers/mist/server`.

**Default:** 10MB (10_000_000 bytes)

**For streaming routes:** This limit doesn't apply (streams can be unlimited)

#### Raise the body size limit <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_routing.gleam#L99-L102"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_large_payload_server() {
  server()
  // 100MB for large JSON payloads
  |> set_max_body_size(100_000_000)
```

Add a router to this server and call `server.listen` to start it.

## Middleware with Streaming

A middleware is a function that takes the request, the context, the services
and the next handler. Give it to a route in the `middleware:` list.

### Request Stream Transformation <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_routing.gleam#L65-L156"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn uppercase_incoming(
  request: Request,
  context: context,
  services: services,
  next: fn(Request, context, services) -> Response,
) -> Response {
  case request.body {
    request.Stream(stream) -> {
      let uppercase_stream = yielder.map(stream, uppercase_item)
      let new_request =
        Request(..request, body: request.Stream(uppercase_stream))
      next(new_request, context, services)
    }
    _ -> next(request, context, services)
  }
}

pub fn end_outgoing_chunks_with_newline(
  request: Request,
  context: context,
  services: services,
  next: fn(Request, context, services) -> Response,
) -> Response {
  let response = next(request, context, services)

  case response.body {
    Stream(stream) -> {
      let newline_stream = yielder.map(stream, append_newline)
      Response(..response, body: Stream(newline_stream))
    }
    _ -> response
  }
}

pub fn create_large_payload_server() {
  server()
  // 100MB for large JSON payloads
  |> set_max_body_size(100_000_000)
}

// try_fold stops at an Error item: the connection broke before the end
fn add_chunk_size(
  total: Int,
  item: Result(BitArray, BodyReadError),
) -> Result(Int, BodyReadError) {
  use chunk <- result.map(item)
  total + byte_size(chunk)
}

fn respond_with_total(counted: Result(Int, BodyReadError)) -> Response {
  case counted {
    Ok(total_bytes) ->
      create_text_response(
        ok,
        "Received " <> to_string(total_bytes) <> " bytes",
      )
    Error(MalformedBody) ->
      create_text_response(bad_request, "The upload stopped before its end")
  }
}

fn is_api_key_header(header: Header) -> Bool {
  header.name == "X-Api-Key"
}

// An Error item stays as it is, so the controller still sees the failure
fn uppercase_item(
  item: Result(BitArray, BodyReadError),
) -> Result(BitArray, BodyReadError) {
  result.map(item, uppercase_chunk)
}

fn uppercase_chunk(chunk: BitArray) -> BitArray {
  uppercase_bytes(chunk, <<>>)
}

fn uppercase_bytes(remaining: BitArray, uppercased: BitArray) -> BitArray {
  case remaining {
    <<byte, rest:bytes>> ->
      uppercase_bytes(rest, <<uppercased:bits, uppercase_byte(byte)>>)
    _ -> uppercased
  }
}

// Only the ASCII letters a to z change. Every byte of a multi-byte UTF-8
// character is 128 or more, so a character split across two chunks is kept.
fn uppercase_byte(byte: Int) -> Int {
  case is_lowercase_ascii(byte) {
    True -> byte - 32
    False -> byte
  }
}
```

### Response Stream Transformation <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_routing.gleam#L82-L160"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn end_outgoing_chunks_with_newline(
  request: Request,
  context: context,
  services: services,
  next: fn(Request, context, services) -> Response,
) -> Response {
  let response = next(request, context, services)

  case response.body {
    Stream(stream) -> {
      let newline_stream = yielder.map(stream, append_newline)
      Response(..response, body: Stream(newline_stream))
    }
    _ -> response
  }
}

pub fn create_large_payload_server() {
  server()
  // 100MB for large JSON payloads
  |> set_max_body_size(100_000_000)
}

// try_fold stops at an Error item: the connection broke before the end
fn add_chunk_size(
  total: Int,
  item: Result(BitArray, BodyReadError),
) -> Result(Int, BodyReadError) {
  use chunk <- result.map(item)
  total + byte_size(chunk)
}

fn respond_with_total(counted: Result(Int, BodyReadError)) -> Response {
  case counted {
    Ok(total_bytes) ->
      create_text_response(
        ok,
        "Received " <> to_string(total_bytes) <> " bytes",
      )
    Error(MalformedBody) ->
      create_text_response(bad_request, "The upload stopped before its end")
  }
}

fn is_api_key_header(header: Header) -> Bool {
  header.name == "X-Api-Key"
}

// An Error item stays as it is, so the controller still sees the failure
fn uppercase_item(
  item: Result(BitArray, BodyReadError),
) -> Result(BitArray, BodyReadError) {
  result.map(item, uppercase_chunk)
}

fn uppercase_chunk(chunk: BitArray) -> BitArray {
  uppercase_bytes(chunk, <<>>)
}

fn uppercase_bytes(remaining: BitArray, uppercased: BitArray) -> BitArray {
  case remaining {
    <<byte, rest:bytes>> ->
      uppercase_bytes(rest, <<uppercased:bits, uppercase_byte(byte)>>)
    _ -> uppercased
  }
}

// Only the ASCII letters a to z change. Every byte of a multi-byte UTF-8
// character is 128 or more, so a character split across two chunks is kept.
fn uppercase_byte(byte: Int) -> Int {
  case is_lowercase_ascii(byte) {
    True -> byte - 32
    False -> byte
  }
}

fn append_newline(chunk: BitArray) -> BitArray {
  append(chunk, <<"\n":utf8>>)
}
```

## Performance Notes

### Chunk Sizing

- **Small chunks (< 1KB)**: More responsive, higher overhead
- **Medium chunks (4-64KB)**: Good balance (recommended)
- **Large chunks (> 1MB)**: Less overhead, less responsive

**Recommendation:** Use 64KB chunks for most cases.

### Backpressure

Yielders provide natural backpressure:
- Client reads slowly → Server generates slowly
- Client stops reading → Server stops generating
- No unbounded buffering
- Memory stays constant

### Memory Usage

#### Buffered response <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_responses.gleam#L30-L34"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_buffered_report(line_count: Int) -> Response {
  // Builds the whole report in memory before the response is sent
  let report = string.repeat("report line\n", line_count)
  create_text_response(ok, report)
}
```

Don't do this for a large report. The whole report is in memory before the
response is sent, so peak memory grows with the size of the report.

#### Streaming response <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_responses.gleam#L36-L42"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_streamed_report(line_count: Int) -> Response {
  // Builds each line only when the client is ready for it
  let stream =
    yielder.repeat(<<"report line\n":utf8>>)
    |> take(line_count)
  create_stream_response(ok, stream, "text/plain")
}
```

Peak memory stays near the size of one chunk, whatever the size of the report.

## Error Handling

### Handle Stream Errors <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_api_responses.gleam#L17-L93"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub type UploadError {
  InvalidChunk
  UploadBroke(BodyReadError)
}

pub fn download(_request: Request, _context, _services) -> Response {
  let stream =
    range(1, 1000)
    |> yielder.map(int_to_byte)

  create_stream_response(ok, stream, "application/octet-stream")
}

pub fn create_buffered_report(line_count: Int) -> Response {
  // Builds the whole report in memory before the response is sent
  let report = string.repeat("report line\n", line_count)
  create_text_response(ok, report)
}

pub fn create_streamed_report(line_count: Int) -> Response {
  // Builds each line only when the client is ready for it
  let stream =
    yielder.repeat(<<"report line\n":utf8>>)
    |> take(line_count)
  create_stream_response(ok, stream, "text/plain")
}

pub fn upload(request: Request, _context, _services) -> Response {
  case request.body {
    Stream(stream) -> respond_to_upload(stream)
    _ -> create_text_response(bad_request, "Expected streaming upload")
  }
}

fn int_to_byte(number: Int) -> BitArray {
  <<number:8>>
}

fn respond_to_upload(
  stream: Yielder(Result(BitArray, BodyReadError)),
) -> Response {
  case process_stream_safely(stream) {
    Ok(message) -> create_text_response(ok, message)
    Error(InvalidChunk) ->
      create_text_response(unprocessable_content, "Upload must be UTF-8 text")
    Error(UploadBroke(_read_error)) ->
      create_text_response(bad_request, "The upload stopped before its end")
  }
}

fn process_stream_safely(
  stream: Yielder(Result(BitArray, BodyReadError)),
) -> Result(String, UploadError) {
  stream
  |> try_fold(0, validate_and_add_chunk_size)
  |> result.map(format_total_bytes_message)
}

// An Error item means that the connection broke before the end of the body
fn validate_and_add_chunk_size(
  total: Int,
  item: Result(BitArray, BodyReadError),
) -> Result(Int, UploadError) {
  use chunk <- try(map_error(item, UploadBroke))
  case is_valid_chunk(chunk) {
    True -> Ok(total + byte_size(chunk))
    False -> Error(InvalidChunk)
  }
}

fn is_valid_chunk(chunk: BitArray) -> Bool {
  is_ok(bit_array.to_string(chunk))
}

fn format_total_bytes_message(total: Int) -> String {
  "Processed " <> int.to_string(total) <> " bytes"
}
```

## Recipes

Short patterns for common streaming tasks, ready to copy. [Stream responses and uploads](../guides/streaming.md) explains them step by step.

### Upload File (Ingress) <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_upload.gleam#L6-L55"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/http/request.{type BodyReadError, type Request, Post, Stream}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{bad_request, ok}
import dream/router.{type Router, route_stream, router}
import gleam/bit_array.{byte_size}
import gleam/int.{to_string}
import gleam/result.{map}
import gleam/yielder.{try_fold}

// Router
pub fn create_router() -> Router(context, services) {
  router()
  |> route_stream(
    method: Post,
    path: "/upload",
    controller: upload_file,
    middleware: [],
  )
}

// Controller
pub fn upload_file(request: Request, _context, _services) -> Response {
  case request.body {
    Stream(stream) ->
      try_fold(stream, 0, add_chunk_size)
      |> respond_with_total
    _ -> create_text_response(bad_request, "Expected streaming upload")
  }
}

fn respond_with_total(counted: Result(Int, BodyReadError)) -> Response {
  case counted {
    Ok(total_bytes) ->
      create_text_response(
        ok,
        "Uploaded " <> to_string(total_bytes) <> " bytes",
      )
    // The connection broke before the client sent the whole body
    Error(_read_error) ->
      create_text_response(bad_request, "The upload stopped before its end")
  }
}

fn add_chunk_size(
  total_bytes: Int,
  item: Result(BitArray, BodyReadError),
) -> Result(Int, BodyReadError) {
  use chunk <- map(item)
  total_bytes + byte_size(chunk)
}
```

### Download/Export CSV (Egress) <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_csv.gleam#L6-L53"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/http/request.{type Request}
import dream/http/response.{
  type Response, create_stream_response, create_text_response,
}
import dream/http/status.{internal_server_error, ok}
import gleam/bit_array.{from_string}
import gleam/float
import gleam/int
import gleam/io.{println_error}
import gleam/yielder.{type Yielder, from_list, map, prepend}

pub type Product {
  Product(id: Int, name: String, price: Float)
}

pub type Services {
  Services(list_products: fn() -> Result(List(Product), String))
}

pub fn export_csv(_request: Request, _context, services: Services) -> Response {
  case services.list_products() {
    Ok(products) -> {
      let csv_stream = products_to_csv_stream(products)
      create_stream_response(ok, csv_stream, "text/csv")
    }
    Error(reason) -> {
      println_error("Service request failed. " <> reason)

      create_text_response(internal_server_error, "Could not load products")
    }
  }
}

fn products_to_csv_stream(products: List(Product)) -> Yielder(BitArray) {
  from_list(products)
  |> map(product_to_csv_row)
  |> prepend("id,name,price\n")
  |> map(from_string)
}

fn product_to_csv_row(product: Product) -> String {
  int.to_string(product.id)
  <> ","
  <> product.name
  <> ","
  <> float.to_string(product.price)
  <> "\n"
}
```

### Server-Sent Events <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_sse.gleam#L6-L63"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/http/request.{type Request}
import dream/http/response.{type Response}
import dream/servers/mist/sse.{
  type Action, type Event, type SSEConnection, create_continuation, event,
  handle_event, stop_connection, upgrade_to_sse,
}
import gleam/erlang/process.{type Selector, type Subject, send}
import gleam/int.{to_string}
import gleam/list.{each}
import gleam/option.{type Option, None}

pub type Services {
  Services(events: List(String))
}

pub type EventMessage {
  Publish(data: String)
}

pub type ProgressMessage {
  ProgressUpdate(percent: Int)
}

pub fn events(request: Request, _context, services: Services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: services.events,
    on_init: publish_events,
    on_message: send_event,
  )
}

pub fn long_task(request: Request, _context, _services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: Nil,
    on_init: start_progress,
    on_message: send_progress,
  )
}

fn publish_events(
  subject: Subject(EventMessage),
  events: List(String),
) -> #(Nil, Option(Selector(EventMessage))) {
  each(events, fn(data) { send(subject, Publish(data)) })
  #(Nil, None)
}

fn send_event(
  state: Nil,
  message: EventMessage,
  connection: SSEConnection,
  _events: List(String),
) -> Action(Nil, EventMessage) {
  let _ = handle_event(connection, event(message.data))
  create_continuation(state)
}
```

Here `Services.events` stands in for a pub/sub feed. `on_init` sends each event
to the SSE actor, and `on_message` writes it to the client.

### Transform Incoming Stream <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_middleware.gleam#L6-L74"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/http/request.{type BodyReadError, type Request, Request}
import dream/http/response.{type Response, Response, Stream}
import gleam/result
import gleam/yielder

pub fn uppercase_middleware(
  request: Request,
  context: context,
  services: services,
  next: fn(Request, context, services) -> Response,
) -> Response {
  case request.body {
    request.Stream(stream) -> {
      let uppercase_stream = yielder.map(stream, uppercase_item)
      let new_request =
        Request(..request, body: request.Stream(uppercase_stream))
      next(new_request, context, services)
    }
    _ -> next(request, context, services)
  }
}

pub fn line_endings_middleware(
  request: Request,
  context: context,
  services: services,
  next: fn(Request, context, services) -> Response,
) -> Response {
  let response = next(request, context, services)

  case response.body {
    Stream(stream) -> {
      let converted_stream =
        stream
        |> yielder.map(convert_line_endings)

      Response(..response, body: Stream(converted_stream))
    }
    _ -> response
  }
}

// An Error item stays as it is, so the controller still sees the failure
fn uppercase_item(
  item: Result(BitArray, BodyReadError),
) -> Result(BitArray, BodyReadError) {
  result.map(item, uppercase_chunk)
}

fn uppercase_chunk(chunk: BitArray) -> BitArray {
  uppercase_bytes(chunk, <<>>)
}

fn uppercase_bytes(remaining: BitArray, uppercased: BitArray) -> BitArray {
  case remaining {
    <<byte, rest:bytes>> ->
      uppercase_bytes(rest, <<uppercased:bits, uppercase_byte(byte)>>)
    _ -> uppercased
  }
}

// Only the ASCII letters a to z change. Every byte of a multi-byte UTF-8
// character is 128 or more, so a character split across two chunks is kept.
fn uppercase_byte(byte: Int) -> Int {
  case is_lowercase_ascii(byte) {
    True -> byte - 32
    False -> byte
  }
}
```

### Transform Outgoing Stream <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_middleware.gleam#L28-L92"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn line_endings_middleware(
  request: Request,
  context: context,
  services: services,
  next: fn(Request, context, services) -> Response,
) -> Response {
  let response = next(request, context, services)

  case response.body {
    Stream(stream) -> {
      let converted_stream =
        stream
        |> yielder.map(convert_line_endings)

      Response(..response, body: Stream(converted_stream))
    }
    _ -> response
  }
}

// An Error item stays as it is, so the controller still sees the failure
fn uppercase_item(
  item: Result(BitArray, BodyReadError),
) -> Result(BitArray, BodyReadError) {
  result.map(item, uppercase_chunk)
}

fn uppercase_chunk(chunk: BitArray) -> BitArray {
  uppercase_bytes(chunk, <<>>)
}

fn uppercase_bytes(remaining: BitArray, uppercased: BitArray) -> BitArray {
  case remaining {
    <<byte, rest:bytes>> ->
      uppercase_bytes(rest, <<uppercased:bits, uppercase_byte(byte)>>)
    _ -> uppercased
  }
}

// Only the ASCII letters a to z change. Every byte of a multi-byte UTF-8
// character is 128 or more, so a character split across two chunks is kept.
fn uppercase_byte(byte: Int) -> Int {
  case is_lowercase_ascii(byte) {
    True -> byte - 32
    False -> byte
  }
}

// Works on bytes, so a UTF-8 character split across two chunks is kept
fn convert_line_endings(chunk: BitArray) -> BitArray {
  convert_line_ending_bytes(chunk, <<>>)
}

fn convert_line_ending_bytes(
  remaining: BitArray,
  converted: BitArray,
) -> BitArray {
  case remaining {
    <<"\n":utf8, rest:bytes>> ->
      convert_line_ending_bytes(rest, <<converted:bits, "\r\n":utf8>>)
    <<byte, rest:bytes>> ->
      convert_line_ending_bytes(rest, <<converted:bits, byte>>)
    _ -> converted
  }
}
```

### Proxy Stream <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_patterns.gleam#L28-L35"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn proxy(_request: Request, _context, _services) -> Response {
  // Simulate proxying from external API
  let stream =
    from_list(["Chunk 1\n", "Chunk 2\n", "Chunk 3\n"])
    |> yielder.map(from_string)

  create_stream_response(ok, stream, "text/plain")
}
```

### Save Upload to File <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_files.gleam#L6-L87"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/http/request.{type BodyReadError, type Request, Stream}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{
  bad_request, created, internal_server_error, ok, unprocessable_content,
}
import gleam/io.{println_error}
import gleam/result
import gleam/string.{inspect}
import gleam/yielder.{type Yielder, Done, Next, prepend, step, try_fold}
import simplifile.{type FileError, append_bits, delete, write_bits}

pub type Services {
  Services(upload_path: String)
}

pub type UploadError {
  EmptyUpload
  InvalidFileType
  // The connection broke before the client sent the whole body
  UploadBroke(BodyReadError)
  SaveFailed(FileError)
}

pub fn save_upload(request: Request, _context, services: Services) -> Response {
  case request.body {
    Stream(stream) -> save_stream_to_disk(stream, services.upload_path)
    _ -> create_text_response(bad_request, "Expected file upload")
  }
}

pub fn upload_image(
  request: Request,
  _context,
  services: Services,
) -> Response {
  case request.body {
    Stream(stream) ->
      validate_and_save(stream, services.upload_path)
      |> create_image_response
    _ -> create_text_response(bad_request, "Expected image upload")
  }
}

fn save_stream_to_disk(
  stream: Yielder(Result(BitArray, BodyReadError)),
  file_path: String,
) -> Response {
  case write_stream_to_file(stream, file_path) {
    Ok(Nil) -> create_text_response(ok, "File saved: " <> file_path)
    Error(UploadBroke(_read_error)) ->
      create_text_response(bad_request, "The upload stopped before its end")
    Error(reason) -> handle_save_error(reason)
  }
}

// Writes each chunk. On an error, deletes the partial file.
fn write_stream_to_file(
  stream: Yielder(Result(BitArray, BodyReadError)),
  file_path: String,
) -> Result(Nil, UploadError) {
  use _ <- result.try(
    write_bits(file_path, <<>>) |> result.map_error(SaveFailed),
  )
  try_fold(stream, Nil, fn(_nothing, item) { append_item(file_path, item) })
  |> result.try_recover(delete_partial_file(file_path, _))
}

fn append_item(
  file_path: String,
  item: Result(BitArray, BodyReadError),
) -> Result(Nil, UploadError) {
  use chunk <- result.try(result.map_error(item, UploadBroke))
  append_bits(file_path, chunk) |> result.map_error(SaveFailed)
}

fn delete_partial_file(
  file_path: String,
  error: UploadError,
) -> Result(Nil, UploadError) {
  use _ <- result.try(delete(file_path) |> result.map_error(SaveFailed))
  Error(error)
}
```

### Validate Upload (First Chunk) <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_files.gleam#L36-L136"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn upload_image(
  request: Request,
  _context,
  services: Services,
) -> Response {
  case request.body {
    Stream(stream) ->
      validate_and_save(stream, services.upload_path)
      |> create_image_response
    _ -> create_text_response(bad_request, "Expected image upload")
  }
}

fn save_stream_to_disk(
  stream: Yielder(Result(BitArray, BodyReadError)),
  file_path: String,
) -> Response {
  case write_stream_to_file(stream, file_path) {
    Ok(Nil) -> create_text_response(ok, "File saved: " <> file_path)
    Error(UploadBroke(_read_error)) ->
      create_text_response(bad_request, "The upload stopped before its end")
    Error(reason) -> handle_save_error(reason)
  }
}

// Writes each chunk. On an error, deletes the partial file.
fn write_stream_to_file(
  stream: Yielder(Result(BitArray, BodyReadError)),
  file_path: String,
) -> Result(Nil, UploadError) {
  use _ <- result.try(
    write_bits(file_path, <<>>) |> result.map_error(SaveFailed),
  )
  try_fold(stream, Nil, fn(_nothing, item) { append_item(file_path, item) })
  |> result.try_recover(delete_partial_file(file_path, _))
}

fn append_item(
  file_path: String,
  item: Result(BitArray, BodyReadError),
) -> Result(Nil, UploadError) {
  use chunk <- result.try(result.map_error(item, UploadBroke))
  append_bits(file_path, chunk) |> result.map_error(SaveFailed)
}

fn delete_partial_file(
  file_path: String,
  error: UploadError,
) -> Result(Nil, UploadError) {
  use _ <- result.try(delete(file_path) |> result.map_error(SaveFailed))
  Error(error)
}

fn validate_and_save(
  stream: Yielder(Result(BitArray, BodyReadError)),
  file_path: String,
) -> Result(Nil, UploadError) {
  // Check the first chunk for magic bytes
  case step(stream) {
    Next(Ok(first_chunk), rest) -> save_if_image(first_chunk, rest, file_path)
    Next(Error(read_error), _rest) -> Error(UploadBroke(read_error))
    Done -> Error(EmptyUpload)
  }
}

fn save_if_image(
  first_chunk: BitArray,
  rest: Yielder(Result(BitArray, BodyReadError)),
  file_path: String,
) -> Result(Nil, UploadError) {
  case is_valid_image_header(first_chunk) {
    // Put the first chunk back in front of the rest of the stream
    True ->
      prepend(rest, Ok(first_chunk))
      |> write_stream_to_file(file_path)
    False -> Error(InvalidFileType)
  }
}

fn is_valid_image_header(chunk: BitArray) -> Bool {
  case chunk {
    // PNG
    <<0x89, 0x50, 0x4E, 0x47, _rest:bits>> -> True
    // JPEG
    <<0xFF, 0xD8, 0xFF, _rest:bits>> -> True
    _ -> False
  }
}

fn create_image_response(result: Result(Nil, UploadError)) -> Response {
  case result {
    Ok(Nil) -> create_text_response(created, "Image saved")
    Error(InvalidFileType) ->
      create_text_response(unprocessable_content, "Not an image")
    Error(EmptyUpload) -> create_text_response(bad_request, "Empty upload")
    Error(UploadBroke(_read_error)) ->
      create_text_response(bad_request, "The upload stopped before its end")
    Error(SaveFailed(_reason)) ->
      create_text_response(internal_server_error, "Upload failed")
  }
}
```

### Server Configuration <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_server.gleam#L6-L40"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/context.{type EmptyContext}
import dream/http/request.{type Request, Get}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{ok}
import dream/router.{type EmptyServices, type Router, route}
import dream/servers/mist/server.{
  bind, listen, router, server, set_max_body_size,
}

pub fn main() {
  let assert Ok(Nil) =
    create_server()
    |> listen(3000)
}

pub fn create_server() {
  server()
  |> router(create_router())
  // 100MB for buffered routes (default is 10MB)
  |> set_max_body_size(100_000_000)
  |> bind("localhost")
}

fn create_router() -> Router(EmptyContext, EmptyServices) {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_text_response(ok, "Hello")
}
```

### Common Patterns

#### Pattern: Large CSV Export <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_patterns.gleam#L20-L70"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub type User {
  User(id: Int, name: String, email: String)
}

pub type Services {
  Services(list_users: fn() -> Result(List(User), String))
}

pub fn proxy(_request: Request, _context, _services) -> Response {
  // Simulate proxying from external API
  let stream =
    from_list(["Chunk 1\n", "Chunk 2\n", "Chunk 3\n"])
    |> yielder.map(from_string)

  create_stream_response(ok, stream, "text/plain")
}

pub fn export_users(
  _request: Request,
  _context,
  services: Services,
) -> Response {
  case services.list_users() {
    Ok(users) -> {
      let header = single(<<"id,name,email\n":utf8>>)
      let rows =
        from_list(users)
        |> yielder.map(user_to_csv_row)
        |> yielder.map(from_string)

      let csv_stream = append(header, rows)

      create_stream_response(ok, csv_stream, "text/csv")
    }
    Error(reason) -> {
      println_error("Service request failed. " <> reason)

      create_text_response(internal_server_error, "Could not load users")
    }
  }
}

pub fn get_users(request: Request, context, services: Services) -> Response {
  let format = get_query_param(request.query, "format")

  get_users_by_format(format, request, context, services)
}

fn user_to_csv_row(user: User) -> String {
  int.to_string(user.id) <> "," <> user.name <> "," <> user.email <> "\n"
}
```

#### Pattern: Progress Updates <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_sse.gleam#L25-L91"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub type ProgressMessage {
  ProgressUpdate(percent: Int)
}

pub fn events(request: Request, _context, services: Services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: services.events,
    on_init: publish_events,
    on_message: send_event,
  )
}

pub fn long_task(request: Request, _context, _services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: Nil,
    on_init: start_progress,
    on_message: send_progress,
  )
}

fn publish_events(
  subject: Subject(EventMessage),
  events: List(String),
) -> #(Nil, Option(Selector(EventMessage))) {
  each(events, fn(data) { send(subject, Publish(data)) })
  #(Nil, None)
}

fn send_event(
  state: Nil,
  message: EventMessage,
  connection: SSEConnection,
  _events: List(String),
) -> Action(Nil, EventMessage) {
  let _ = handle_event(connection, event(message.data))
  create_continuation(state)
}

fn start_progress(
  subject: Subject(ProgressMessage),
  _dependencies: Nil,
) -> #(Subject(ProgressMessage), Option(Selector(ProgressMessage))) {
  send(subject, ProgressUpdate(0))
  #(subject, None)
}

fn send_progress(
  subject: Subject(ProgressMessage),
  message: ProgressMessage,
  connection: SSEConnection,
  _dependencies: Nil,
) -> Action(Subject(ProgressMessage), ProgressMessage) {
  let _ = handle_event(connection, percent_to_event(message.percent))
  case message.percent >= 100 {
    True -> stop_connection()
    False -> {
      send(subject, ProgressUpdate(message.percent + 25))
      create_continuation(subject)
    }
  }
}

fn percent_to_event(percent: Int) -> Event {
  event("{\"progress\": " <> to_string(percent) <> "}")
}
```

#### Pattern: Conditional Streaming <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_patterns.gleam#L62-L92"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn get_users(request: Request, context, services: Services) -> Response {
  let format = get_query_param(request.query, "format")

  get_users_by_format(format, request, context, services)
}

fn user_to_csv_row(user: User) -> String {
  int.to_string(user.id) <> "," <> user.name <> "," <> user.email <> "\n"
}

fn export_users_json(services: Services) -> Response {
  services.list_users()
  |> result.map(users_to_json)
  |> result.map(create_json_response(ok, _))
  |> lazy_unwrap(fn() {
    create_text_response(internal_server_error, "Could not load users")
  })
}

fn users_to_json(users: List(User)) -> String {
  array(users, user_to_json)
  |> json.to_string()
}

fn user_to_json(user: User) -> Json {
  object([
    #("id", json.int(user.id)),
    #("name", string(user.name)),
    #("email", string(user.email)),
  ])
}
```

### Testing Streaming <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/streaming_quick_unit_test.gleam#L6-L42"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/http/response.{Stream, create_stream_response}
import dream/http/status.{ok}
import dream_test/matchers.{be_equal, fail_with, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/list.{length}
import gleam/yielder.{map, range, to_list}

pub fn tests() -> TestSuite {
  describe("streaming", [
    it("yields expected chunks", fn() {
      // Arrange
      let stream =
        range(1, 3)
        |> map(int_to_byte)

      // Act
      let response =
        create_stream_response(ok, stream, "application/octet-stream")

      // Assert
      case response.body {
        Stream(chunks) ->
          to_list(chunks)
          |> length()
          |> should()
          |> be_equal(3)
          |> or_fail_with("Should have 3 chunks")
        _ -> Ok(fail_with("Expected Stream body"))
      }
    }),
  ])
}

fn int_to_byte(number: Int) -> BitArray {
  <<number:8>>
}
```

## See Also

- [Stream responses and uploads](../guides/streaming.md) - The streaming guide, with multipart form uploads
- [Render HTML and other formats](../guides/templates.md) - A streamed CSV export
- [Streaming Example](../../examples/streaming_capabilities/) - Working code
