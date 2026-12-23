# Streaming Capabilities Example

**Complete showcase of Dream's streaming features.**

This example demonstrates all streaming patterns in Dream:
1. **Ingress Streaming**: Receive large uploads without buffering
2. **Egress Streaming**: Send large responses without buffering  
3. **Bi-Directional Streaming**: Transform data both ways
4. **Streaming Middleware**: Process chunks as they flow
5. **Proxy Streaming**: Forward streams from external sources

## Quick Start

### Start the server <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/test/integration/start.sh#L3-L4"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
cd examples/streaming_capabilities
make run
```

Server starts on `http://localhost:3000`

## Endpoints

### 1. Ingress Streaming (Upload)

Stream a file to the server. Server counts bytes without loading into RAM.

#### Send the request <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/test/integration/readme.sh#L5-L9"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
# Create a test file
echo "Hello World from a large file" > test.txt

# Upload (streaming - no buffering)
curl -X POST --data-binary @test.txt http://localhost:3000/upload
```

The response counts the 30 bytes of the file, with its line break:

#### The upload response <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/test/integration/readme_output.txt#L1"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
Uploaded 30 bytes successfully
```

**How it works:**
- Route marked with `route_stream(method: Post, ...)` (not `route(...)`)
- `request.body` is `Stream(Yielder(BitArray))`
- Controller processes chunks without buffering
- Memory usage stays constant

### 2. Egress Streaming (Download)

Stream generated data from server.

#### Send the request <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/test/integration/readme.sh#L12-L13"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
curl http://localhost:3000/download > output.txt
head -n 3 output.txt
```

The first lines of the file:

#### The first lines of the file <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/test/integration/readme_output.txt#L2-L4"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
Line 1
Line 2
Line 3
```

**How it works:**
- Controller returns `create_stream_response(status, stream, content_type)`
- Yielder generates 1000 lines on demand
- Client receives chunks as they're generated
- Transfer-Encoding: chunked (automatic)

### 3. Bi-Directional Transformation

Send data, middleware transforms it both ways.

#### Send the request <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/test/integration/readme.sh#L15"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
curl -X POST -d "hello world" http://localhost:3000/echo_transform
```

The response:

#### The transformed response <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/test/integration/readme_output.txt#L5"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
HELLO_WORLD
```

**Data flow:**
1. Client sends: `"hello world"`
2. Incoming middleware: `"hello world"` → `"HELLO WORLD"` (uppercase)
3. Controller echoes stream
4. Outgoing middleware: `"HELLO WORLD"` → `"HELLO_WORLD"` (replace spaces)
5. Client receives: `"HELLO_WORLD"`

### 4. Proxy Streaming

Stream from simulated "upstream" source.

#### Send the request <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/test/integration/readme.sh#L18"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
curl http://localhost:3000/proxy
```

The response:

#### The proxied response <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/test/integration/readme_output.txt#L6-L15"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
Chunk 1
Chunk 2
Chunk 3
Chunk 4
Chunk 5
Chunk 6
Chunk 7
Chunk 8
Chunk 9
Chunk 10
```

**How it works:**
- Simulates streaming from external API
- No buffering between upstream and client
- Memory efficient for large proxied responses
- If the upstream stream fails, the response ends with a
  `Proxy stream failed: ...` line, because the 200 status is already sent

## Testing

### Run Integration Tests

From the repository root:

#### Run the integration tests <a href="https://github.com/TrustBound/dream/blob/3.0.0/scripts/test-integration.sh#L15"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
(cd examples/streaming_capabilities && make test-integration)
```

This will:
1. Build the Gleam application
2. Start the server on port 3000
3. Run Cucumber tests against all endpoints
4. Verify streaming behavior
5. Stop the server

### Test Coverage

All streaming patterns are tested:
- ✅ Ingress streaming (upload with size validation)
- ✅ Egress streaming (download with line count)
- ✅ Bi-directional transformation (input → output transform)
- ✅ Empty body handling
- ✅ Error responses

## Code Structure

The example has these source files:

### List the source files <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/test/integration/readme.sh#L31"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
find src -type f | sort
```

### The source files <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/test/integration/readme_output.txt#L24-L28"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
src/controllers/stream_controller.gleam
src/main.gleam
src/middleware/transform_middleware.gleam
src/router.gleam
src/services.gleam
```

- `src/controllers/stream_controller.gleam`: the streaming controllers.
- `src/middleware/transform_middleware.gleam`: the streaming middleware.
- The integration tests are in `test/integration/`.

## Key Concepts

### Streaming Routes

A route must enable request streaming. `route_stream` gives the controller the body as `Stream(Yielder(BitArray))` in `request.body`. `route` reads the whole body first and gives it as `Text(String)`, or as `Bytes(BitArray)` when the body is not valid UTF-8. A streaming response does not need `route_stream`: `/download` is a plain `route`.

#### Router <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/router.gleam#L21-L48"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create() -> Router(EmptyContext, Services) {
  router()
  // 1. Ingress Streaming (Uploads)
  // POST /upload - Streams data directly to "disk" (simulated)
  |> route_stream(
    method: Post,
    path: "/upload",
    controller: upload,
    middleware: [],
  )
  // 2. Egress Streaming (Downloads)
  // GET /download - Streams generated data back to client
  |> route(method: Get, path: "/download", controller: download, middleware: [])
  // 3. Bi-Directional Streaming Middleware
  // POST /echo_transform - Uppercase IN -> Underscore OUT
  |> route_stream(
    method: Post,
    path: "/echo_transform",
    controller: apply_echo,
    middleware: [
      apply_uppercase_incoming,
      apply_space_replacement,
    ],
  )
  // 4. Proxy Streaming
  // GET /proxy - Streams from external API to client
  |> route(method: Get, path: "/proxy", controller: proxy, middleware: [])
}
```

### Request Streaming

The controller folds over the chunks with `yielder.try_fold`, so it never holds the whole body in memory. Each item of the stream is `Ok(chunk)`, or `Error(MalformedBody)` when the connection broke before the end of the body. `try_fold` stops at that item, and the controller answers 400:

#### Upload controller <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/controllers/stream_controller.gleam#L22-L45"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
/// Ingress Streaming: Receives a stream and "saves" it (logs size)
///
/// ```gleam
/// import controllers/stream_controller.{upload}
///
/// pub fn handle_request(request, context, services) {
///   upload(request, context, services)
/// }
/// ```
pub fn upload(
  request: Request,
  _context: EmptyContext,
  _services: Services,
) -> Response {
  case request.body {
    // Consume the stream "saving" it. try_fold stops at an Error item.
    Stream(stream) ->
      stream
      |> try_fold(0, add_chunk_size)
      |> respond_to_upload
    Text(_) | Bytes(_) ->
      create_text_response(bad_request, "Expected streaming request body")
  }
}
```

#### Count the bytes and answer <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/controllers/stream_controller.gleam#L125-L145"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
fn add_chunk_size(
  accumulator: Int,
  item: Result(BitArray, BodyReadError),
) -> Result(Int, BodyReadError) {
  use chunk <- result.map(item)
  // Simulate saving to disk
  accumulator + byte_size(chunk)
}

fn respond_to_upload(counted: Result(Int, BodyReadError)) -> Response {
  case counted {
    Ok(total_bytes) ->
      create_text_response(
        ok,
        "Uploaded " <> to_string(total_bytes) <> " bytes successfully",
      )
    // The connection broke before the client sent the whole body
    Error(_read_error) ->
      create_text_response(bad_request, "The upload stopped before its end")
  }
}
```

### Response Streaming

The controller makes the chunks on demand and gives the yielder to `create_stream_response`:

#### Download controller <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/controllers/stream_controller.gleam#L47-L65"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
/// Egress Streaming: Generates data on the fly and streams it out
///
/// ```gleam
/// import controllers/stream_controller.{download}
///
/// pub fn handle_request(request, context, services) {
///   download(request, context, services)
/// }
/// ```
pub fn download(
  _request: Request,
  _context: EmptyContext,
  _services: Services,
) -> Response {
  // Generate a stream of numbers
  let stream = range(1, 1000) |> map(create_line)

  create_stream_response(ok, stream, "text/plain")
}
```

#### Make one chunk <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/controllers/stream_controller.gleam#L147-L150"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
fn create_line(n: Int) -> BitArray {
  let line = "Line " <> to_string(n) <> "\n"
  from_string(line)
}
```

### Streaming Middleware

Middleware can transform streams. `uppercase_incoming` changes each request chunk before the controller reads it. `replace_space_outgoing` in the same file changes each response chunk:

#### Uppercase the request stream <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/middleware/transform_middleware.gleam#L14-L41"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
/// Middleware that converts all incoming stream chunks to uppercase
///
/// ```gleam
/// import middleware/transform_middleware.{apply_uppercase_incoming}
///
/// pub fn process_request(request, context, services, next) {
///   apply_uppercase_incoming(request, context, services, next)
/// }
/// ```
pub fn apply_uppercase_incoming(
  request: Request,
  context: EmptyContext,
  services: Services,
  next: fn(Request, EmptyContext, Services) -> Response,
) -> Response {
  case request.body {
    Stream(stream) -> {
      let transformed_stream =
        stream
        |> yielder.map(format_uppercase_item)

      let new_request = Request(..request, body: Stream(transformed_stream))
      next(new_request, context, services)
    }
    // If not a stream, pass through unchanged
    Text(_) | Bytes(_) -> next(request, context, services)
  }
}
```

## Memory Efficiency

### Buffered vs Streaming

**Buffered (regular routes):**
- Loads entire request body into memory as `Text` or `Bytes`
- Good for: JSON APIs, form submissions (< 1MB)
- Memory: O(request_size)

**Streaming (streaming routes):**
- Processes request in chunks
- Good for: File uploads, large payloads (> 1MB)
- Memory: O(chunk_size) - constant!

### Example: 100MB File Upload

A route made with `route` loads the full body before the controller runs, so a 100MB upload uses 100MB of memory. The example's `/download` route is a buffered route:

#### Buffered route <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/router.gleam#L33"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  |> route(method: Get, path: "/download", controller: download, middleware: [])
```

A route made with `route_stream` gives the body in chunks (64KB by default), so memory use stays the same for any upload size. The example's `/upload` route is a streaming route:

#### Streaming route <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/router.gleam#L25-L30"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  |> route_stream(
    method: Post,
    path: "/upload",
    controller: upload,
    middleware: [],
  )
```

## Best Practices

### 1. Use Streaming for Large Data

Do not build a large response as one `String` and send it with `create_text_response`: the full response is then in memory. Give `create_stream_response` a yielder instead, so memory use stays constant:

#### Stream the response <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/controllers/stream_controller.gleam#L61-L64"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  // Generate a stream of numbers
  let stream = range(1, 1000) |> map(create_line)

  create_stream_response(ok, stream, "text/plain")
```

### 2. Handle Empty Streams

An upload can have an empty body. A fold over an empty stream gives its start value, `Ok(0)`, so the upload controller replies "Uploaded 0 bytes successfully" with no special case:

#### Fold handles an empty stream <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/controllers/stream_controller.gleam#L38-L41"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
    Stream(stream) ->
      stream
      |> try_fold(0, add_chunk_size)
      |> respond_to_upload
```

### 3. Validate Chunks Early

Check each chunk when it arrives, and decide what to do with bad input. `uppercase_chunk` changes a chunk only when it is valid UTF-8, and passes other chunks through unchanged:

#### Check one chunk <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/middleware/transform_middleware.gleam#L80-L90"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
fn format_uppercase_chunk(chunk: BitArray) -> BitArray {
  case to_string(chunk) {
    Ok(text) -> {
      text
      |> uppercase
      |> from_string
    }
    // If invalid UTF-8, pass through (or handle error)
    Error(Nil) -> chunk
  }
}
```

## Use Cases

### File Uploads
- User avatars
- Document uploads
- Video uploads
- Batch imports

### Large Exports
- CSV exports (millions of rows)
- Log file exports
- Database dumps
- Report generation

### Real-Time Data
- Server-Sent Events
- Progress updates
- Log tailing
- Live metrics

### Proxying
- API gateway patterns
- Media streaming
- Download acceleration
- Caching proxies

## Learn More

- **[Streaming Guide](../../docs/guides/streaming.md)** - Complete streaming documentation
- **[How It Works](../../docs/concepts/how-it-works.md)** - Request flow and streaming
- **[Testing Guide](../../docs/contributing/testing.md)** - Test streaming endpoints

## Related Examples

- [`streaming`](../streaming/) - HTTP client streaming
- [`multi_format`](../multi_format/) - CSV export streaming  
- [`tasks`](../tasks/) - Production app with various features
- [`database`](../database/) - Database operations

---

**This example showcases Dream's streaming capabilities. Study the code to understand memory-efficient data handling patterns.**
