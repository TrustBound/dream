[README](https://hexdocs.pm/dream/3.0.0/) > [Guides](https://hexdocs.pm/dream/3.0.0/guides/index.html) > Upgrade from Dream 2 to 3

# Upgrade from Dream 2 to 3

Dream 3.0.0 has breaking changes. A request body is one `RequestBody` value, the compiler enforces the order of the server builder, `validate_json` returns every error, and Dream runs on its own HTTP server packages. Most projects need only the request body change. This guide takes you through the upgrade in order: update the dependency, let the compiler list what broke, then fix one area at a time, each with the Dream 2 code next to the Dream 3 code.

## Table of Contents

- [What you'll build](#what-youll-build)
- [Before you start](#before-you-start)
- [Which steps you need](#which-steps-you-need)
- [Step 1: Update the dependency](#step-1-update-the-dependency)
- [Step 2: Replace mist and glisten](#step-2-replace-mist-and-glisten)
- [Step 3: Read request bodies as a RequestBody](#step-3-read-request-bodies-as-a-requestbody)
- [Step 4: Put the server builder in order](#step-4-put-the-server-builder-in-order)
- [Step 5: Name the new methods](#step-5-name-the-new-methods)
- [Step 6: Answer every validation error](#step-6-answer-every-validation-error)
- [Step 7: Move the ConnectionClosed work to on_close](#step-7-move-the-connectionclosed-work-to-on_close)
- [Step 8: Move from pog and squirrel](#step-8-move-from-pog-and-squirrel)
- [Step 9: Handle the result of listen](#step-9-handle-the-result-of-listen)
- [Step 10: Update calls of get_server and response.convert](#step-10-update-calls-of-get_server-and-responseconvert)
- [Step 11: Answer the Conflict error](#step-11-answer-the-conflict-error)
- [Step 12: Check the behavior changes](#step-12-check-the-behavior-changes)
- [Step 13: Update your tests to dream_test 3](#step-13-update-your-tests-to-dream_test-3)
- [Step 14: Replace path dependencies on the Dream modules](#step-14-replace-path-dependencies-on-the-dream-modules)
- [Step 15: Upgrade the Dream modules to their new major versions](#step-15-upgrade-the-dream-modules-to-their-new-major-versions)
- [Step 16: Rename the property readers](#step-16-rename-the-property-readers)
- [Update imports and handle failures](#update-imports-and-handle-failures)
- [Test your code](#test-your-code)
- [Common pitfalls](#common-pitfalls)
- [What is new in Dream 3](#what-is-new-in-dream-3)
- [Where to go next](#where-to-go-next)

## What you'll build

By the end of this guide, your project:

- Depends on Dream 3.0.0 and compiles.
- Reads request bodies as `Text`, `Bytes` or `Stream`, and answers a broken upload.
- Builds the server in the order that the compiler enforces.
- Stops with a non-zero exit code when the server cannot start.
- Expects the new answers: `405` for a wrong method, `413` for a body over the limit.

## Before you start

You need a project that uses Dream 2, with its tests passing on Dream 2, so every failure after the upgrade is about the upgrade. Commit first, so you can compare.

Each Dream 2 example on this page has the label **Code at 2.4.1**: the code is a copy of a file at the 2.4.1 tag, and the link opens that file at the shown lines. The docs check compares each one with that file at the tag. Each Dream 3 example is a tested snippet or a file of Dream 3.0.0 itself, and the docs check compares it with that file.

## Which steps you need

Do the steps in order. Steps 1 and 3 apply to most projects. The other steps apply only when your code uses what the table names. If your `gleam.toml` has a `path =` dependency on a Dream module, do Steps 14 and 15 directly after Step 1.

| Your code uses | What changed | Step |
|:---|:---|:---|
| Any Dream 2 version | The requirement is `>= 3.0.0 and < 4.0.0`, and `gleam_stdlib` must be 1.x. | [Step 1](#step-1-update-the-dependency) |
| `mist` or `glisten` in `gleam.toml` | Dream uses `dream_http_server` and `dream_socket_server`, which define the same modules. | [Step 2](#step-2-replace-mist-and-glisten) |
| `request.body`, `request.stream`, or code that builds a `Request` | `body` is a `RequestBody`. The `stream` field is gone. | [Step 3](#step-3-read-request-bodies-as-a-requestbody) |
| The `Dream` type, or `context()` or `services()` after `router()` | `Dream` has a fourth type parameter, and the builder order is checked. | [Step 4](#step-4-put-the-server-builder-in-order) |
| A `case` over every `Method` | `Method` has `Connect`, `Trace` and `Other(String)`. | [Step 5](#step-5-name-the-new-methods) |
| `validate_json` | It returns a list of errors. | [Step 6](#step-6-answer-every-validation-error) |
| `websocket.ConnectionClosed` | It is removed. `on_close` runs when the connection closes. | [Step 7](#step-7-move-the-connectionclosed-work-to-on_close) |
| `pog`, `squirrel`, `cigogne` or `dream_postgres` 2.x | The guides use `dream_postgres` 3.0, `dream_model` and `dream_migrate`. | [Step 8](#step-8-move-from-pog-and-squirrel) |
| `server.listen` in `main` | It returns a `Result`. | [Step 9](#step-9-handle-the-result-of-listen) |
| `dream.get_server` or `response.convert` | `get_server` takes `RisksUnderstood`. `convert` takes the Mist request. | [Step 10](#step-10-update-calls-of-get_server-and-responseconvert) |
| A `case` over every `Error` | `Error` has `Conflict(String)`, which gives 409. | [Step 11](#step-11-answer-the-conflict-error) |
| Tests or clients that check status codes or error texts | Some answers and messages changed. | [Step 12](#step-12-check-the-behavior-changes) |
| Tests from the Dream 2 testing guide | No change is necessary. The new guide uses `dream_test` 3. | [Step 13](#step-13-update-your-tests-to-dream_test-3) |
| A `path =` dependency on a module folder of Dream, such as `deps/dream/modules/http_client` | The modules left the Dream repository. Each one is a Hex package. | [Step 14](#step-14-replace-path-dependencies-on-the-dream-modules) |
| `dream_http_client`, `dream_mock_server`, `dream_postgres`, `dream_config`, `dream_ets`, `dream_json`, `dream_opensearch` or `dream_test` | Each module has a new major version with breaking changes. | [Step 15](#step-15-upgrade-the-dream-modules-to-their-new-major-versions) |
| `cookie_name`, `cookie_value`, `get_cookie_value`, `header_name`, `header_value`, `field_optional` or `error.message` | Each one starts with `get_`. | [Step 16](#step-16-rename-the-property-readers) |

## Step 1: Update the dependency

Change the Dream line in the `[dependencies]` of your `gleam.toml`:

```toml
[dependencies]
dream = ">= 3.0.0 and < 4.0.0"
```

Then download it:

```bash
gleam deps update dream
```

Dream 2.4.1 accepted `gleam_stdlib` from 0.44. Dream 3.0.0 requires `>= 1.0.0 and < 2.0.0`. If your `gleam.toml` names an older `gleam_stdlib`, change it to `>= 1.0.0 and < 2.0.0` as well.

If your `gleam.toml` has a `path =` dependency on a Dream module, do [Step 14](#step-14-replace-path-dependencies-on-the-dream-modules) and [Step 15](#step-15-upgrade-the-dream-modules-to-their-new-major-versions) now, before you build.

Then run `gleam build`. Each error names a file and a line. The steps below say which change each error comes from.

## Step 2: Replace mist and glisten

Dream's server packages define the same modules as `mist` and `glisten`, and Gleam stops the build with a duplicate module error when two packages do. Replace `mist` with `dream_http_server`, as Dream's own `gleam.toml` did:

### Replace `mist` with `dream_http_server` <a href="https://github.com/TrustBound/dream/compare/2.4.1...3.0.0#diff-7cd1e07e743a743d849d706b1dafd77e5839325c3b7327d3f060335605d525be"><img align="right" alt="Tested diff" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-diff-lightgreen.svg?style=flat-square"></a>

```diff
--- a/gleam.toml
+++ b/gleam.toml
 [dependencies]
-gleam_stdlib = ">= 0.44.0 and < 2.0.0"
-mist = ">= 5.0.3 and < 6.0.0"
+dream_errors = ">= 2.0.0 and < 3.0.0"
+gleam_stdlib = ">= 1.3.0 and < 2.0.0"
+# dream's HTTP server: a fork of mist 6.0.3 with HTTP/2 fixes, published under
+# its own name with mist's module names.
+dream_http_server = ">= 2.1.0 and < 3.0.0"
```

Replace `glisten` with `dream_socket_server = ">= 1.0.1 and < 2.0.0"` in the same way. Your `import mist` and `import glisten` lines stay as they are, because the module names are the same.

## Step 3: Read request bodies as a RequestBody

**What changed.** `Request.body` is a `RequestBody`, and the `Request.stream` field is gone. In Dream 2 the request had two fields:

### The body fields of `Request` <a href="https://github.com/TrustBound/dream/blob/2.4.1/src/dream/http/request.gleam#L155-L158"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
    remote_address: option.Option(String),
    body: String,
    stream: option.Option(Yielder(BitArray)),
    headers: List(Header),
```

In Dream 3 it has one:

### The body field of `Request` <a href="https://github.com/TrustBound/dream/blob/3.0.0/src/dream/http/request.gleam#L214-L218"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
    host: Option(String),
    port: Option(Int),
    remote_address: Option(String),
    body: RequestBody,
    headers: List(Header),
```

A `RequestBody` has three shapes:

### The `RequestBody` type <a href="https://github.com/TrustBound/dream/blob/3.0.0/src/dream/http/request.gleam#L276-L294"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub type RequestBody {
  /// The body is already decoded as UTF-8 text.
  Text(String)
  /// Keep binary data intact without attempting to decode it.
  Bytes(BitArray)
  /// Consume the body one chunk at a time.
  Stream(Yielder(Result(BitArray, BodyReadError)))
}

/// Why a read of a streamed request body failed
///
/// The server reports one cause. `MalformedBody` means that the server could
/// not read the rest of the body: the connection closed before the end of
/// the body, no data came in the read timeout, or the chunked framing was
/// not valid. The server does not tell these cases apart.
pub type BodyReadError {
  /// Invalid chunk framing or a stream that ended before the last chunk.
  MalformedBody
}
```

- On a route made with `route`, a body that is valid UTF-8 arrives as `Text`. An empty body is `Text("")`. Any other body arrives as `Bytes`, with the exact bytes.
- On a route made with `route_stream`, the body arrives as `Stream`. Each item is `Ok(chunk)`, or one `Error(MalformedBody)` when a read from the connection fails, for example when the client closed the connection before the end of the body. The stream ends after the `Error` item.

**Why.** In Dream 2, a body that was not valid UTF-8 (for example a PNG or a PDF upload) reached the controller as `""`, with no error. The `body` and `stream` fields could also disagree. One value with three shapes removes both problems, and it matches `ResponseBody`.

### A controller that parses JSON

Use the new `require_json`. It reads the body as text, parses the JSON, runs your decoder, and returns `BadRequest` with the reason when a step fails. The database example made this change. In Dream 2 it had a helper that validated `request.body`:

### The helper that parsed a `String` body <a href="https://github.com/TrustBound/dream/blob/2.4.1/examples/database/src/controllers/users_controller.gleam#L19-L24"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
fn parse_user_data(body: String) -> Result(#(String, String), Error) {
  case validate_json(body, user.decoder()) {
    Ok(d) -> Ok(d)
    Error(_) -> Error(BadRequest("Invalid user data"))
  }
}
```

The controller called the helper:

### The call of the helper <a href="https://github.com/TrustBound/dream/blob/2.4.1/examples/database/src/controllers/users_controller.gleam#L67-L72"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
  let result = {
    use data <- result.try(parse_user_data(request.body))
    let #(name, email) = data
    let db = services.database.connection
    user_operations.create_user(db, name, email)
  }
```

In Dream 3 the helper is gone, and the controller calls `require_json`:

### Parse a JSON body with `require_json` <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/database/src/controllers/users_controller.gleam#L84-L88"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  let result = {
    use #(name, email) <- result.try(require_json(request, decoder()))
    let database = services.database.connection
    create_user(name, email, database)
  }
```

Use `validate_json(text, decoder)` when you already have a `String`. It returns a list of errors: [Step 6](#step-6-answer-every-validation-error) shows the change.

### A controller that needs the body as text

Use `get_body_as_string(request)`. It returns `Error(InvalidUtf8)` for invalid UTF-8 and `Error(ReadFailed(reason))` for a failed stream:

### Read a text body with `get_body_as_string` <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request.gleam#L41-L49"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn show_body(request: Request, _context, _services) -> Response {
  case get_body_as_string(request) {
    Ok(body) -> create_text_response(ok, body)
    Error(ReadFailed(_)) ->
      create_text_response(bad_request, "Body read failed")
    Error(InvalidUtf8) ->
      create_text_response(bad_request, "Body is not valid UTF-8")
  }
}
```

### A controller or middleware that reads the stream

Match `Stream` on `request.body` in place of `Some` on `request.stream`. Each item is a `Result`, so fold with `yielder.try_fold` and answer the `Error` item. The streaming example made this change. In Dream 2 it matched `request.stream`:

### Read `request.stream` <a href="https://github.com/TrustBound/dream/blob/2.4.1/examples/streaming_capabilities/src/controllers/stream_controller.gleam#L20-L31"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
  case request.stream {
    Some(stream) -> {
      // Consume the stream "saving" it
      let total_bytes = stream |> yielder.fold(0, accumulate_chunk_size)

      text_response(
        status.ok,
        "Uploaded " <> int.to_string(total_bytes) <> " bytes successfully",
      )
    }
    None -> text_response(status.bad_request, "Expected streaming request body")
  }
```

In Dream 3 it matches `request.body`:

### Read a stream from `request.body` <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/controllers/stream_controller.gleam#L36-L44"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  case request.body {
    // Consume the stream "saving" it. try_fold stops at an Error item.
    Stream(stream) ->
      stream
      |> try_fold(0, add_chunk_size)
      |> respond_to_upload
    Text(_) | Bytes(_) ->
      create_text_response(bad_request, "Expected streaming request body")
  }
```

In Dream 2 the fold function got each chunk:

### Fold over chunks <a href="https://github.com/TrustBound/dream/blob/2.4.1/examples/streaming_capabilities/src/controllers/stream_controller.gleam#L87-L91"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
fn accumulate_chunk_size(acc: Int, chunk: BitArray) -> Int {
  let size = bit_array.byte_size(chunk)
  // Simulate saving to disk
  acc + size
}
```

In Dream 3 it gets the `Result` and stops at an `Error`. The controller answers the `Error` with 400:

### Fold over `Result` items <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/streaming_capabilities/src/controllers/stream_controller.gleam#L125-L145"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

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

A controller that saves the stream to a file deletes the partial file when it gets the `Error` item. [Stream responses and uploads](https://hexdocs.pm/dream/3.0.0/guides/streaming.html) shows the full example.

### Code that builds a `Request`

Tests and middleware that build a `Request` remove `stream:` and give `body:` a `RequestBody`. Dream's test fixtures made this change. In Dream 2 they set both fields:

### Build a `Request` with `body` and `stream` <a href="https://github.com/TrustBound/dream/blob/2.4.1/test/fixtures/request.gleam#L22-L25"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
    remote_address: option.None,
    body: "",
    stream: option.None,
    headers: [],
```

In Dream 3 they set `body` only:

### Build a `Request` with a `RequestBody` <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/fixtures/request.gleam#L22-L26"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
    host: None,
    port: None,
    remote_address: None,
    body: Text(""),
    headers: [],
```

A streamed request put the yielder in `stream`:

### Build a streamed request in Dream 2 <a href="https://github.com/TrustBound/dream/blob/2.4.1/test/fixtures/request.gleam#L60-L66"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
pub fn create_streaming_request(
  method: Method,
  path: String,
  stream: yielder.Yielder(BitArray),
) -> Request {
  Request(..create_request(method, path), stream: option.Some(stream))
}
```

In Dream 3 the yielder goes in `body`, with each chunk in `Ok`:

### Build a streamed request in Dream 3 <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/fixtures/request.gleam#L70-L76"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_streaming_request(
  method: Method,
  path: String,
  stream: Yielder(BitArray),
) -> Request {
  Request(..create_request(method, path), body: Stream(yielder.map(stream, Ok)))
}
```

### A module that uses request and response bodies together

`Text`, `Bytes` and `Stream` are also the `ResponseBody` constructors. Qualify the request side: `request.Text`, `request.Bytes`, `request.Stream`.

### Other body changes

- `require_form` returns `BadRequest("Request body is not text")` for a body that is not text. It also reads a `Stream` body.
- A binary upload on a `route` arrives as `Bytes`. In Dream 2 it arrived as `""`.

## Step 4: Put the server builder in order

**What changed.** The `Dream` type has a fourth type parameter, `router`. In Dream 2 it had three:

### The `Dream` type in Dream 2 <a href="https://github.com/TrustBound/dream/blob/2.4.1/src/dream/dream.gleam#L71-L80"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
pub opaque type Dream(server, context, services) {
  Dream(
    server: server,
    router: option.Option(Router(context, services)),
    context: context,
    services: option.Option(services),
    max_body_size: Int,
    bind_interface: option.Option(String),
  )
}
```

In Dream 3 the router is a type parameter:

### The `Dream` type in Dream 3 <a href="https://github.com/TrustBound/dream/blob/3.0.0/src/dream/dream.gleam#L100-L111"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub opaque type Dream(server, context, services, router) {
  Dream(
    server: server,
    router: router,
    context: context,
    services: services,
    max_body_size: Int,
    bind_interface: Option(String),
    tls: Option(Tls),
    shutdown_timeout: Int,
  )
}
```

The parameter is `NoRouter` until you call `server.router()`, and then it is the `Router(context, services)` you gave. The compiler enforces the builder order:

- `server.context()` and `server.services()` accept only an app that has no router yet. Call them before `server.router()`.
- `server.listen()` and `server.start_with_handle()` accept only an app that has a router.
- `server.router()` accepts only an app that has no router yet, so you call it one time.
- `bind()`, `set_max_body_size()` and `tls()` work before or after `router()`.

The accessors in `dream/dream` follow the new shape. `get_router` returns `NoRouter` or the router, not an `Option`. `get_services` returns the services, not an `Option`. `create` takes the router state and the services without an `Option`.

**Why.** A router's type includes the context and services types: `Router(context, services)`. `context()` and `services()` change those types, so a router given before them cannot stay in the app. In Dream 2, `context()` and `services()` dropped the router with no error, and `listen()` crashed at start.

**How to upgrade.**

- If the build fails with a type mismatch between `NoRouter` and `Router(...)`, move `context()` and `services()` above `router()`, and make sure that `router()` comes before `listen()`.
- If you write the `Dream` type, add the fourth parameter. This app has its own context and services, in the right order:

### Context, services, router, in that order <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_core_dream_type.gleam#L26-L38"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_server() -> Dream(
  Builder(Connection, ResponseData),
  MyContext,
  Services,
  Router(MyContext, Services),
) {
  server()
  |> context(MyContext(request_id: "", user: None))
  |> services(Services(
    database_url: "postgres://localhost/app",
    cache_size: 100,
  ))
  |> router(my_router())
```

- If you use `dream.get_router` or `dream.get_services`, remove the `Some` and `None` cases.

## Step 5: Name the new methods

**What changed.** `Method` has three more variants: `Connect`, `Trace` and `Other(String)`. A `case` that names every `Method` value does not compile until it has a branch for each one. Dream's own `method_to_string` made this change. In Dream 2 it named seven methods:

### Seven methods <a href="https://github.com/TrustBound/dream/blob/2.4.1/src/dream/http/request.gleam#L210-L220"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
pub fn method_to_string(method: Method) -> String {
  case method {
    Get -> "GET"
    Post -> "POST"
    Put -> "PUT"
    Delete -> "DELETE"
    Patch -> "PATCH"
    Options -> "OPTIONS"
    Head -> "HEAD"
  }
}
```

In Dream 3 it names the new ones too:

### Name the new methods <a href="https://github.com/TrustBound/dream/blob/3.0.0/src/dream/http/request.gleam#L382-L395"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn method_to_string(method: Method) -> String {
  case method {
    Get -> "GET"
    Post -> "POST"
    Put -> "PUT"
    Delete -> "DELETE"
    Patch -> "PATCH"
    Options -> "OPTIONS"
    Head -> "HEAD"
    Connect -> "CONNECT"
    Trace -> "TRACE"
    Other(name) -> name
  }
}
```

`Other` holds the name exactly as the client sent it. `parse_method` gives `Some(Connect)` and `Some(Trace)` for those names in any case, and `Some(Other(name))` for another valid method token, such as `"PURGE"`. It gives `None` only for text that is not a method token, such as `"GET /"`. In Dream 2 it gave `None` for every name except the seven standard ones.

## Step 6: Answer every validation error

**What changed.** `validate_json` returns `Result(a, List(ValidationError))`. A body with two wrong fields gives two errors, in the order of the decoder. A JSON syntax error gives a list with one error. In Dream 2 it gave only the first error:

### `validate_json` returns one error <a href="https://github.com/TrustBound/dream/blob/2.4.1/src/dream/http/validation.gleam#L143-L146"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
pub fn validate_json(
  body: String,
  decoder: decode.Decoder(decoded_type),
) -> Result(decoded_type, ValidationError) {
```

In Dream 3 it gives all of them:

### `validate_json` returns a list of errors <a href="https://github.com/TrustBound/dream/blob/3.0.0/src/dream/http/validation.gleam#L231-L234"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn validate_json(
  body: String,
  decoder: Decoder(decoded_type),
) -> Result(decoded_type, List(ValidationError)) {
```

A controller that answered one error now answers the list, for example with one JSON object for each field:

### Answer with every validation error <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_validate_json.gleam#L30-L46"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
fn create_post_from_json(body: String) -> Response {
  case validate_json(body, post_decoder()) {
    Ok(post) -> {
      // Valid post data - proceed with business logic
      create_json_response(created, post_to_json(post))
    }

    Error(validation_errors) -> {
      // One object for each field that failed
      let errors_json =
        object([
          #("errors", array(validation_errors, validation_error_to_json)),
        ])
      create_json_response(bad_request, to_string(errors_json))
    }
  }
}
```

`require_json` joins the messages with `"; "` in its `BadRequest`.

## Step 7: Move the ConnectionClosed work to on_close

**What changed.** The `websocket.Message` type has no `ConnectionClosed` any more. In Dream 2 it had four variants:

### The WebSocket `Message` in Dream 2 <a href="https://github.com/TrustBound/dream/blob/2.4.1/src/dream/servers/mist/websocket.gleam#L109-L118"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
pub type Message(custom) {
  /// A text frame received from the client
  TextMessage(String)
  /// A binary frame received from the client
  BinaryMessage(BitArray)
  /// A custom message from the application (via selector)
  CustomMessage(custom)
  /// The connection was closed
  ConnectionClosed
}
```

In Dream 3 it has three:

### The WebSocket `Message` in Dream 3 <a href="https://github.com/TrustBound/dream/blob/3.0.0/src/dream/servers/mist/websocket.gleam#L132-L139"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub type Message(custom) {
  /// A text frame received from the client
  TextMessage(String)
  /// A binary frame received from the client
  BinaryMessage(BitArray)
  /// A custom message from the application (via selector)
  CustomMessage(custom)
}
```

`ConnectionClosed` never arrived: a close frame from the client and a dropped connection call `on_close`, and the server sends no message to `on_message`. `dream_http_server` 2.0.0 removed `Closed` and `Shutdown` from `mist.WebsocketMessage`, which `ConnectionClosed` came from. A `case` that names `websocket.ConnectionClosed` does not compile.

**What to do.** Delete the `ConnectionClosed` branch of your `on_message` handler. Do the work of that branch in `on_close`, which runs once when the connection closes. [Build a chat with WebSockets](https://hexdocs.pm/dream/3.0.0/guides/websockets.html) shows a handler with `on_close`.

## Step 8: Move from pog and squirrel

**What changed.** The guides and the examples use three Dream packages for PostgreSQL:

- [`dream_postgres`](https://github.com/TrustBound/dream_postgres) 3.0, with its own driver, in place of `pog`, `dream_postgres_client` and `dream_postgres` 2.x.
- [`dream_model`](https://github.com/TrustBound/dream_model), which generates typed functions from your `.sql` files, in place of `squirrel` and `dream_sql_generator`.
- [`dream_migrate`](https://github.com/TrustBound/dream_migrate), which runs the migrations, in place of `cigogne`. It reads the `_migrations` table of cigogne and keeps your migration files.

Your app can stay on its old packages: Dream 3.0.0 does not depend on any of them.

**What to do.**

1. Follow [Upgrading to 3.0](https://github.com/TrustBound/dream_postgres/blob/3.0.0/docs/guides/upgrading-to-3.md) of `dream_postgres`: it gives each 2.x and `pog` function its new form.
2. In `[dev-dependencies]`, replace `squirrel` or `dream_sql_generator` with `dream_model`. Add a `returns` hint to each `.sql` file, then run `gleam run -m dream_model`.
3. Replace `cigogne` with `dream_migrate`, and add a migration module that calls `run_command_line`. Run `validate` first: see [Moving from cigogne](https://github.com/TrustBound/dream_migrate/blob/1.0.0/docs/guides/running-migrations.md#moving-from-cigogne).

[Build a database-backed JSON API](https://hexdocs.pm/dream/3.0.0/guides/database-api.html) shows the full setup.

## Step 9: Handle the result of listen

**What changed.** `server.listen` returns `Result(Nil, actor.StartError)`. When the server starts, it still blocks and does not return. When the server cannot start, it returns the error. In Dream 2 it returned `Nil` and stopped the program with a panic:

### `listen` in Dream 2 <a href="https://github.com/TrustBound/dream/blob/2.4.1/src/dream/servers/mist/server.gleam#L339-L349"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
pub fn listen(
  dream_instance: dream.Dream(
    mist.Builder(Connection, ResponseData),
    context,
    services,
  ),
  port: Int,
) -> Nil {
  listen_internal(dream_instance, port, True)
  |> panic_on_start_error
}
```

### `listen` in Dream 3 <a href="https://github.com/TrustBound/dream/blob/3.0.0/src/dream/servers/mist/server.gleam#L695-L706"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn listen(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    Router(context, services),
  ),
  port: Int,
) -> Result(Nil, StartError) {
  use started <- map(start_listener(dream_instance, port))
  shutdown_on_sigterm(started.pid)
  sleep_forever()
```

The compiler does not find every call that you must change:

- A `main` with no return annotation that ends with `listen` compiles with no error and no warning. Gleam gives `main` the type of its last value, `Result(Nil, actor.StartError)`.
- A `main` with `-> Nil` does not compile. The compiler reports `Type mismatch` with the found type `Result(Nil, actor.StartError)`.
- A `listen` call that is not the last expression compiles with the warning `Unused result value`.

In the first case, the start error is lost. When the server cannot start, for example because another program uses the port, `listen` returns the `Error`, `main` returns it, and the program stops with exit code 0 and no message.

This was the `main` of the `simple` example. It compiles with Dream 3 and has this problem:

### `main` in Dream 2 <a href="https://github.com/TrustBound/dream/blob/2.4.1/examples/simple/src/main.gleam#L6-L11"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
pub fn main() {
  dream.new()
  |> router(create_router())
  |> bind("localhost")
  |> listen(3000)
}
```

**How to fix it.** Search your code for `listen(`, and handle the `Result` at each call. Put `let assert Ok(Nil) =` in front of the call. A server that cannot start is a fault of the deployment, so the program must stop. `let assert` stops it with the error and a non-zero exit code, and the platform can start it again:

### `main` in Dream 3 <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/simple/src/main.gleam#L17-L25"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn main() {
  let assert Ok(Nil) =
    server()
    |> router(create_router())
    |> bind("localhost")
    // Refuse a buffered request body over 1 MB
    |> set_max_body_size(1_000_000)
    |> listen(3000)
}
```

A program that must do something else on a start error can match on the `Error` value in place of `let assert`.

## Step 10: Update calls of get_server and response.convert

Most apps do not call these two functions. Skip this step if your code does not use them.

**What changed in `get_server`.** The `risks_understood` argument is the value `RisksUnderstood`, not a `Bool`. A call with `False` panicked in Dream 2. In Dream 3 it does not compile:

### `get_server` in Dream 2 <a href="https://github.com/TrustBound/dream/blob/2.4.1/src/dream/dream.gleam#L176-L185"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
pub fn get_server(
  dream: Dream(server, context, services),
  risks_understood risks: Bool,
) -> server {
  case risks {
    True -> dream.server
    False ->
      panic as "dream.get_server() requires risks_understood: True. This function breaks Dream's server abstraction and couples your code to Mist. Read the documentation to understand the risks before proceeding."
  }
}
```

### `get_server` in Dream 3 <a href="https://github.com/TrustBound/dream/blob/3.0.0/src/dream/dream.gleam#L246-L251"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn get_server(
  dream: Dream(server, context, services, router),
  risks_understood _risks: RisksUnderstood,
) -> server {
  dream.server
}
```

### The `RisksUnderstood` type <a href="https://github.com/TrustBound/dream/blob/3.0.0/src/dream/dream.gleam#L137-L140"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub type RisksUnderstood {
  /// Explicitly acknowledge that accessing the underlying server bypasses Dream's guarantees.
  RisksUnderstood
}
```

**How to fix it.** Replace `risks_understood: True` with `risks_understood: dream.RisksUnderstood`.

**What changed in `response.convert`.** `convert` from `dream/servers/mist/response` takes the Mist request first, and it converts a `Stream` body too. In Dream 2 it panicked on a `Stream` body:

### `convert` in Dream 2 <a href="https://github.com/TrustBound/dream/blob/2.4.1/src/dream/servers/mist/response.gleam#L52"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
pub fn convert(dream_resp: Response) -> http_response.Response(ResponseData) {
```

### `convert` in Dream 3 <a href="https://github.com/TrustBound/dream/blob/3.0.0/src/dream/servers/mist/response.gleam#L106-L109"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn convert(
  mist_request: Request(Connection),
  dream_response: Response,
) -> http_response.Response(ResponseData) {
```

**How to fix it.** Give the Mist request as the first argument. `convert_stream` is private now: call `convert` for every body.

## Step 11: Answer the Conflict error

**What changed.** `Error` has one more variant: `Conflict(String)`. `error_to_status_code` gives `409` for it. Use it when a request clashes with the current state of a resource: a unique value that is already taken, an edit against a stale version, or a state change that the current state does not allow. A `case` that names every `Error` value does not compile until it has a `Conflict` branch. The `simple` example had this helper in Dream 2:

### `handle_error` in Dream 2 <a href="https://github.com/TrustBound/dream/blob/2.4.1/examples/simple/src/utilities/response_helpers.gleam#L11-L24"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```gleam
pub fn handle_error(err: Error) -> Response {
  case err {
    error.BadRequest(msg) ->
      text_response(status.bad_request, "Bad Request: " <> msg)
    error.Unauthorized(_msg) ->
      text_response(status.unauthorized, "Unauthorized")
    error.Forbidden(_msg) -> text_response(status.forbidden, "Forbidden")
    error.NotFound(msg) -> text_response(status.not_found, "Not Found: " <> msg)
    error.UnprocessableContent(msg) ->
      text_response(status.unprocessable_content, "Unprocessable: " <> msg)
    error.InternalServerError(_msg) ->
      text_response(status.internal_server_error, "Internal Server Error")
  }
}
```

**How to fix it.** Add a `Conflict` branch. In Dream 3 the helper answers `409` with the message:

### `handle_error` in Dream 3 <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/simple/src/utilities/response_helpers.gleam#L25-L39"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn handle_error(failure: Error) -> Response {
  case failure {
    BadRequest(message) ->
      create_text_response(bad_request, "Bad Request: " <> message)
    Unauthorized(_message) -> create_text_response(unauthorized, "Unauthorized")
    Forbidden(_message) -> create_text_response(forbidden, "Forbidden")
    NotFound(message) ->
      create_text_response(not_found, "Not Found: " <> message)
    Conflict(message) -> create_text_response(conflict, "Conflict: " <> message)
    UnprocessableContent(message) ->
      create_text_response(unprocessable_content, "Unprocessable: " <> message)
    InternalServerError(_message) ->
      create_text_response(internal_server_error, "Internal Server Error")
  }
}
```

If your code answered a taken unique value with `UnprocessableContent` or `InternalServerError`, return `Conflict` in its place, so the client gets `409`.

## Step 12: Check the behavior changes

These changes compile with no error, but a test or a client can see them:

- **405 for a known path with another method.** A request whose path matches a route, with a method that no route of the path has, gets `405 Method Not Allowed` with an `Allow` header and the body `Method not allowed`. In Dream 2 it got `404 Route not found`. A client or a test that expects `404` for a wrong method must expect `405`. A path that no route matches still gets `404`.
- **Body over the size limit.** A buffered body over `max_body_size` gets `413 Content Too Large` with the body `Request body too large`. In Dream 2 it got `400` with an empty body, and a chunked body over the limit reached the controller. A body that cannot be read still gets `400`, now with the body `Request body could not be read`.
- **Router fallback.** When a route fits the start of a path but fails deeper down, the router tries the next route. With `/users/:id/posts` and `/users/**rest`, `GET /users/1/comments` finds `/users/**rest`. In Dream 2 it returned 404. A wildcard route can receive requests that got a 404 before.
- **Methods.** A request with CONNECT, TRACE or another method without its own constructor gets the route of that method, or the 405 or 404 above. In Dream 2 it ran the GET route of its path.
- **Missing path parameter message.** `get_int_param`, `get_string_param`, `require_int` and `require_string` give `Missing required path parameter: id` for a missing parameter, the message of `get_param`. In Dream 2 they gave `Missing id parameter`.
- **`server.stop`.** `stop` stops the server from any process, and it returns after the server is down. In Dream 2 it did nothing unless the process that started the server called it.
- **Broadcaster.** The broadcaster removes a subscriber when the process that subscribed stops. You do not have to call `unsubscribe` before a WebSocket or SSE connection ends. New function: `broadcaster.count_subscribers`.
- **Form, query string and cookie values.** A value that contains `=` is kept. `token=a=b` gives the value `a=b`. In Dream 2 the form field and the query parameter were dropped, and the cookie value was empty.
- **SSE `on_init` selector.** The selector that `on_init` returns is used, as in Dream 2.4.
- **Cookie `Expires`.** The `Set-Cookie` header writes `expires` as an HTTP date, `Expires=Tue, 14 Nov 2023 22:13:20 GMT`. In Dream 2 it was the number of seconds, which browsers ignore.
- **IPv6 `remote_address`.** An IPv6 client gives its real address, such as `2601:282:a00:b38::421d`. In Dream 2 every IPv6 client was `::1`.
- **Binary static files.** `static.serve` sends a file that is not UTF-8 as `Bytes` with status 200. In Dream 2 it answered 404. A UTF-8 file is still `Text`.
- **Connection after an unread body.** Over HTTP/1.1, the server closes the connection after it answers a request whose body it did not read to its end, and sends `connection: close`. A client that sends a body Dream refuses (`404`, `405`, `413`) opens a new connection for its next request. HTTP clients do that by themselves.

## Step 13: Update your tests to dream_test 3

The testing guide shows tests for `dream_test` 3.0.0. Dream 3.0.0 does not need a change to your tests, and they can stay on `dream_test` 1.x. To use the code of the new guide, set `dream_test = ">= 3.0.0 and < 4.0.0"` in `[dev-dependencies]` and run `gleam deps update dream_test`. Then change your tests as the [dream_test 2.0.0 release notes](https://github.com/TrustBound/dream_test/blob/2.0.0/releases/release-2.0.0.md) and the [dream_test upgrade guide](https://hexdocs.pm/dream_test/3.0.0/guides/upgrading-to-3.html) show.

## Step 14: Replace path dependencies on the Dream modules

**What changed.** In Dream 2, the modules were folders of the Dream repository: `modules/config`, `modules/ets`, `modules/http_client`, `modules/json`, `modules/mock_server`, `modules/opensearch` and `modules/postgres`. Some apps used them through a `path =` dependency on a Dream checkout, such as `deps/dream/modules/http_client`. The modules left the Dream repository. Each one now has its own repository, and you get it from Hex. Dream's `database` example used path dependencies:

### Path dependencies on Dream and its modules <a href="https://github.com/TrustBound/dream/blob/2.4.1/examples/database/gleam.toml#L7-L9"><img align="right" alt="Code at 2.4.1" src="https://img.shields.io/badge/%F0%9F%93%9C_code_at-2.4.1-lightgrey.svg?style=flat-square"></a>

```toml
dream = { path = "../.." }
dream_json = { path = "../../modules/json" }
dream_postgres = { path = "../../modules/postgres" }
```

**What to do.** Replace each `path =` entry with the Hex requirement from this table. Replace the `dream` entry with `dream = ">= 3.0.0 and < 4.0.0"`, as Step 1 shows.

| Package | Folder in Dream 2.4.1 | Requirement for Dream 3 |
|:---|:---|:---|
| `dream_config` | `modules/config` | `">= 2.0.0 and < 3.0.0"` |
| `dream_ets` | `modules/ets` | `">= 3.1.0 and < 4.0.0"` |
| `dream_http_client` | `modules/http_client` | `">= 6.1.0 and < 7.0.0"` |
| `dream_json` | `modules/json` | `">= 2.0.0 and < 3.0.0"` |
| `dream_mock_server` | `modules/mock_server` | `">= 2.0.0 and < 3.0.0"` |
| `dream_opensearch` | `modules/opensearch` | `">= 4.1.0 and < 5.0.0"` |
| `dream_postgres` | `modules/postgres` | `">= 3.0.0 and < 4.0.0"` |
| `dream_test` | Not in Dream. It has its own repository. | `">= 3.1.0 and < 4.0.0"` |

The `recorded_tests` example of Dream 3 names `dream_postgres` 3.0 in its `gleam.toml`:

### `dream_postgres` of the recorded_tests example <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/recorded_tests/gleam.toml#L10-L11"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```toml
dream_postgres = { git = "https://github.com/TrustBound/dream_postgres.git", ref = "1ef5bf28a14b24e9a42a2734c16011d3c5dbcdf6" }
dream_errors = ">= 2.0.0 and < 3.0.0"
```

The `fake_api` example gets the mock server and the test framework from Hex as dev dependencies:

### The dev dependencies from Hex <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/fake_api/gleam.toml#L15-L16"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```toml
dream_mock_server = ">= 2.0.0 and < 3.0.0"
dream_test = ">= 3.1.0 and < 4.0.0"
```

Then run `gleam deps update`, and delete the Dream checkout if nothing else uses it. Each of these versions is a new major version. Do [Step 15](#step-15-upgrade-the-dream-modules-to-their-new-major-versions) next.

## Step 15: Upgrade the Dream modules to their new major versions

**What changed.** Each module that works with Dream 3 is a new major version, with breaking changes. Find each module that your `gleam.toml` names in this table. Then read its release notes, which have a migration guide.

| Package | In Dream 2.4.1 | For Dream 3 | Main breaking changes | Release notes |
|:---|:---|:---|:---|:---|
| `dream_http_client` | 5.1.2 | 6.0.0 | Response and recorded bodies are `BitArray`, errors are typed values, and the recorder mode is a type. The list below gives the details. | [6.0.0](https://github.com/TrustBound/dream_http_client/blob/6.0.0/releases/release-6.0.0.md) |
| `dream_mock_server` | 1.1.1 | 2.0.0 | `MockRoute.method` is an `Option` of the `Method` from `gleam/http`, not of Dream's `Method`. `ServerHandle` is its own type. `router.create_router` and `config.MockConfigContext` are removed. | [2.0.0](https://github.com/TrustBound/dream_mock_server/blob/2.0.0/releases/release-2.0.0.md) |
| `dream_postgres` | 1.0.2 | 2.0.0 | It uses `dream_postgres_client` in place of `pog`. `from_url` returns a `Result`, and it uses the user and the password of the URL. | [2.0.0](https://github.com/TrustBound/dream_postgres/blob/2.0.0/releases/release-2.0.0.md) |
| `dream_test` | 1.x | 3.0.0 | Two major versions: 2.0.0 brought a new runner and tests that return a `Result`. 3.0.0 has one `TestSuite` type, and `runner.run` returns a `RunReport`. [Step 13](#step-13-update-your-tests-to-dream_test-3) tells when to do this. | [2.0.0](https://github.com/TrustBound/dream_test/blob/3.0.0/releases/release-2.0.0.md), [3.0.0](https://github.com/TrustBound/dream_test/blob/3.0.0/releases/release-3.0.0.md) |
| `dream_config` | 1.0.2 | 2.0.0 | Errors are `ConfigError` and `LoadError` values, not text. `load_dotenv` keeps a variable that is set. `get_required` refuses an empty value. | [2.0.0](https://github.com/TrustBound/dream_config/blob/2.0.0/releases/release-2.0.0.md) |
| `dream_ets` | 2.0.0 | 3.0.0 | `member`, `match`, `match_object`, `select` and `update_element` return a `Result`. `config.keypos` is removed. `size` counts every value of a bag table. | [3.0.0](https://github.com/TrustBound/dream_ets/blob/3.0.0/releases/release-3.0.0.md) |
| `dream_json` | 1.0.2 | 2.0.0 | A timestamp is an RFC 3339 string. | [2.0.0](https://github.com/TrustBound/dream_json/blob/2.0.0/releases/release-2.0.0.md) |
| `dream_opensearch` | 2.1.0 | 4.0.0 | Two major versions: 3.0.0 needs `dream_http_client` 6 and gives `Error(body)` for a 4xx or 5xx answer. 4.0.0 makes `client.new` return a `Result` and the errors typed values. | [3.0.0](https://github.com/TrustBound/dream_opensearch/blob/4.0.0/releases/release-3.0.0.md), [4.0.0](https://github.com/TrustBound/dream_opensearch/blob/4.0.0/releases/release-4.0.0.md) |
| `dream_http_server` (in place of `mist`) | `mist` 5.x | 2.1.0 | `WebsocketMessage` has no `Closed` and no `Shutdown`. [Step 2](#step-2-replace-mist-and-glisten) and [Step 7](#step-7-move-the-connectionclosed-work-to-on_close) show the changes. | [2.0.0](https://github.com/TrustBound/mist/releases/tag/v2.0.0), [2.1.0](https://github.com/TrustBound/mist/releases/tag/v2.1.0) |

**`dream_http_client` 6.0.0 in detail.** These changes break the most code:

- **Bodies are bytes.** `HttpResponse.body`, `RecordedRequest.body`, the body of a recorded response, and the value of `client.get_body` are `BitArray`, not `String`. Read a response as text with `client.body_text(response)`, which returns `Error(Nil)` for a body that is not UTF-8.
- **Typed errors.** `RequestError` holds a `TransportError`, and `StreamError` holds a `StreamFailure`, in place of a `String`. `client.transport_error_to_string` gives the old text.
- **The recorder mode is a type.** `recorder.mode` takes `recorder.Record`, `recorder.Playback` or `recorder.Passthrough`, not a `String`. For a mode in a text, such as an environment variable, use `recorder.parse_mode`.
- **`StreamMessage.DecodeError` is removed.** Remove its branch from each `case`.
- **The Erlang module changed.** Requests go through gun, not `httpc`. Code that calls the Erlang module directly, such as a test double, must change: `dream_httpc_shim:request_sync/5` is now `dream_http_shim:request_sync/8`. The arguments are the method, the URL, the headers, the body, the timeout, the connection timeout, the redirect flag and the connection settings.
- **Header order on the wire.** `add_header` puts the new header at the start of the list, as in 5.x. 6.0.0 sends the headers in the order of the list, so the header that you add last goes first. In 5.x, `httpc` moved standard headers, such as `content-type` and `authorization`, to its own fixed places. A server or a test that reads the headers in the order they arrive can see a new order.

## Step 16: Rename the property readers

**What changed.** A function that reads one property of a value starts with `get_`, like every other reader in Dream. The old names are gone, with no alias. The compiler names each call that you must change.

| Dream 2 | Dream 3 | Module |
|:---|:---|:---|
| `cookie_name(cookie)` | `get_cookie_name(cookie)` | `dream/http/cookie`, `dream/http/transaction`, `dream/http/api` |
| `cookie_value(cookie)` | `get_cookie_value(cookie)` | `dream/http/cookie`, `dream/http/transaction`, `dream/http/api` |
| `get_cookie_value(cookies, name)` | `get_cookie_value_by_name(cookies, name)` | `dream/http/cookie`, `dream/http/transaction`, `dream/http/api` |
| `header_name(header)` | `get_header_name(header)` | `dream/http/header`, `dream/http/transaction`, `dream/http/api` |
| `header_value(header)` | `get_header_value(header)` | `dream/http/header`, `dream/http/transaction`, `dream/http/api` |
| `field_optional(form, name)` | `get_optional_field(form, name)` | `dream/http/params`, `dream/http/api` |
| `error.message(error)` | `error.get_error_message(error)` | `dream/http/error` |

**How to fix it.** Rename each call. Take care with `get_cookie_value`: in Dream 2 it looked up a cookie by name in a list. In Dream 3 that lookup is `get_cookie_value_by_name`, and `get_cookie_value` reads the value of one cookie. A call with the Dream 2 arguments does not compile, so the compiler finds each one.

### Read cookies, headers, form fields and errors in Dream 3 <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/upgrading_property_readers.gleam#L26-L30"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  let theme = get_cookie_value_by_name(cookies, "theme")
  let header_name = get_header_name(header)
  let header_value = get_header_value(header)
  let note = get_optional_field(form, "note")
  let message = get_error_message(failure)
```

## Update imports and handle failures

Change the convenience import to `dream/http/api`. If your code imports individual request, response or cookie modules, keep those imports. Rename the functions in the table wherever you use them, including pipeline steps and function values. The public `dream/router` module stays in place.

| Earlier name | Dream 3 name |
| --- | --- |
| `dream/controllers/static.with_custom_404` | `dream/controllers/static.set_custom_404` |
| `dream/controllers/static.with_directory_listing` | `dream/controllers/static.set_directory_listing` |
| `dream/controllers/static.without_index` | `dream/controllers/static.remove_index` |
| `dream/dream.execute_route` | `dream/dream.run_route` |
| `dream/http` | `dream/http/api` |
| `dream/http.binary_response` | `dream/http/api.create_binary_response` |
| `dream/http.empty_response` | `dream/http/api.create_empty_response` |
| `dream/http.html_response` | `dream/http/api.create_html_response` |
| `dream/http.json_response` | `dream/http/api.create_json_response` |
| `dream/http.redirect_response` | `dream/http/api.create_redirect_response` |
| `dream/http.secure_cookie` | `dream/http/api.create_secure_cookie` |
| `dream/http.simple_cookie` | `dream/http/api.create_cookie` |
| `dream/http.stream_response` | `dream/http/api.create_stream_response` |
| `dream/http.text_response` | `dream/http/api.create_text_response` |
| `dream/http/cookie.secure_cookie` | `dream/http/cookie.create_secure_cookie` |
| `dream/http/cookie.simple_cookie` | `dream/http/cookie.create_cookie` |
| `dream/http/error.to_status_code` | `dream/http/error.error_to_status_code` |
| `dream/http/response.binary_response` | `dream/http/response.create_binary_response` |
| `dream/http/response.empty_response` | `dream/http/response.create_empty_response` |
| `dream/http/response.html_response` | `dream/http/response.create_html_response` |
| `dream/http/response.json_response` | `dream/http/response.create_json_response` |
| `dream/http/response.redirect_response` | `dream/http/response.create_redirect_response` |
| `dream/http/response.sse_response` | `dream/http/response.create_sse_response` |
| `dream/http/response.stream_response` | `dream/http/response.create_stream_response` |
| `dream/http/response.text_response` | `dream/http/response.create_text_response` |
| `dream/router.build_controller_chain` | `dream/router.run_controller_chain` |
| `dream/router.stream_route` | `dream/router.route_stream` |
| `dream/router/parser` | `dream/routing/parser` |
| `dream/router/trie` | `dream/routing/trie` |
| `dream/servers/mist/request.convert_metadata` | `dream/servers/mist/request.request_to_metadata` |
| `dream/servers/mist/server.listen_with_handle` | `dream/servers/mist/server.start_with_handle` |
| `dream/servers/mist/server.max_body_size` | `dream/servers/mist/server.set_max_body_size` |
| `dream/servers/mist/sse.continue_connection` | `dream/servers/mist/sse.create_continuation` |
| `dream/servers/mist/sse.continue_connection_with_selector` | `dream/servers/mist/sse.create_continuation_with_selector` |
| `dream/servers/mist/sse.event_id` | `dream/servers/mist/sse.set_event_id` |
| `dream/servers/mist/sse.event_name` | `dream/servers/mist/sse.set_event_name` |
| `dream/servers/mist/sse.event_retry` | `dream/servers/mist/sse.set_event_retry` |
| `dream/servers/mist/sse.send_event` | `dream/servers/mist/sse.handle_event` |
| `dream/servers/mist/websocket.continue_connection` | `dream/servers/mist/websocket.create_continuation` |
| `dream/servers/mist/websocket.continue_connection_with_selector` | `dream/servers/mist/websocket.create_continuation_with_selector` |
| `dream/servers/mist/websocket.send_binary` | `dream/servers/mist/websocket.handle_binary_send` |
| `dream/servers/mist/websocket.send_text` | `dream/servers/mist/websocket.handle_text_send` |
| `dream/servers/mist/websocket.upgrade_websocket` | `dream/servers/mist/websocket.start_websocket` |

### Running middleware and upgrading connections

Pass `middleware, controller, request, context, services` to `run_controller_chain` in that order. It returns the response directly. For the Mist adapter, keep the value returned by `handler.create` and call `handler.handle_request(request, handler)`. Stop importing `dream/servers/mist/internal`. Its process-local handoff has been removed.

Return the response from `start_websocket` or `upgrade_to_sse`. When transforming a response, preserve its `Upgrade` body and set the headers on that response. The adapter runs the callback only for status 200. A rejection therefore stays an HTTP response. If you match on `ResponseBody`, handle `Upgrade` alongside text, bytes and streams.

In WebSocket callbacks, use `on_init(dependencies, connection)` and `on_message(state, message, dependencies, connection)`. Send with `handle_text_send(message, connection)` or `handle_binary_send(data, connection)`. The SSE writer still takes `handle_event(connection, event)`.

### Keeping the cause

The request and transaction parameter readers now return `BadRequest(message)` on failure. Match that constructor before displaying a message. For `get_body_as_string`, handle invalid UTF-8 separately from a stream failure. Preserve the read error for logging and avoid sending it to the client.

The functions in `dream/errors` convert failures to Dream Errors 2 while retaining the original reason. Use the mapping for the operation that failed.

| Operation | Failure to handle | Mapping |
| --- | --- | --- |
| HTTP and parameter access | `dream/http/error.Error` | `http_error_to_error` |
| Body text | `InvalidUtf8` or `ReadFailed(reason)` | `body_text_error_to_error` |
| WebSocket send | `SendFailed(reason)` | `send_error_to_error` |
| SSE write | `EventWriteFailed` | `event_error_to_error` |
| Subscriber count | `CountTimeout` | `count_error_to_error` |

## Test your code

Run your tests:

```bash illustration
gleam test
```

A failure after the upgrade is one of the changes above. A test that expects `404` for a wrong method, `400` for a large body, or `Missing id parameter` belongs to [Step 12](#step-12-check-the-behavior-changes). A test that builds a `Request` belongs to [Step 3](#step-3-read-request-bodies-as-a-requestbody). [Test your controllers and your app](https://hexdocs.pm/dream/3.0.0/guides/testing.html) shows how to test controllers, routes and a running server with Dream 3.

## Common pitfalls

**A duplicate module error for `mist`.** *Symptom:* the build stops because two packages define the module `mist`. *Fix:* remove `mist` from `gleam.toml`, as [Step 2](#step-2-replace-mist-and-glisten) shows. `dream_http_server` gives the module.

**A type mismatch between `NoRouter` and `Router`.** *Symptom:* the build fails at `server.context()`, `server.services()` or `server.listen()`. *Fix:* call `context()` and `services()` before `router()`, and `router()` before `listen()`.

**An empty body after the upgrade.** *Symptom:* a controller that matched `Text(body)` gets no text for an upload. *Fix:* a body that is not valid UTF-8 arrives as `Bytes`. Match `Bytes` too, or use `body_as_string` and answer its `Error`.

**A name clash between `Text` of a request and of a response.** *Symptom:* the compiler says that `Text` is a `ResponseBody` where you meant a `RequestBody`. *Fix:* write `request.Text`, `request.Bytes` and `request.Stream` on the request side.

**A server that does not start, with exit code 0.** *Symptom:* the program stops at once with no message, and nothing listens on the port. *Fix:* `main` returns the `Error` of `listen`. Put `let assert Ok(Nil) =` in front of the call, as [Step 9](#step-9-handle-the-result-of-listen) shows.

## What is new in Dream 3

These additions need no change to your code. Use them when they help.

**Route groups with `scope`.** `router.scope` adds every route of a second router under a path prefix, with a middleware that runs before the routes of the group. The controllers of the group can take a different context type, for example a context that always holds the signed-in user. A scope with `path: ""` groups routes with no prefix:

### Two scopes in one router <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/guide_routing_scope_app.gleam#L87-L91"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_router() -> Router(Context, EmptyServices) {
  router()
  |> scope(path: "/members", with: require_member, routes: member_routes())
  |> scope(path: "", with: cache_for_a_minute, routes: public_routes())
}
```

[Step 7 of the routing guide](https://hexdocs.pm/dream/3.0.0/guides/routing.html#step-7-group-routes-under-a-prefix-and-a-scope) shows the full example.

Other additions:

- **`Conflict` and 409.** Return `Conflict(message)` when a request clashes with the current state of a resource. [Step 11](#step-11-answer-the-conflict-error) shows it.
- **`server.shutdown_gracefully`.** It stops a server and lets running requests finish, for at most the time that you give. On `SIGTERM`, a server that `listen` started does the same. [Start, stop and troubleshoot the server](https://hexdocs.pm/dream/3.0.0/guides/operating.html#step-4-start-and-stop-a-server-from-code) shows it.
- **HTTPS and HTTP/2.** `server.tls` serves HTTPS, and clients get HTTP/2. [Serve HTTPS and HTTP/2](https://hexdocs.pm/dream/3.0.0/guides/http2.html) shows the setup.
- **`require_json` and `get_body_as_string`.** They read a request body in one step. [Read request data safely](https://hexdocs.pm/dream/3.0.0/guides/request-data.html) shows them.
- **New guides.** The guides now cover routing, configuration, calls to other APIs, caches and rate limits, background work, search, and tests with recorded HTTP calls, recorded queries and a fake API. [Guides](https://hexdocs.pm/dream/3.0.0/guides/index.html) lists them all.

### Handle file responses

If your middleware matches every response body, handle `File(path)` alongside
`Text`, `Bytes`, `Stream` and `Upgrade`. Pass the path through without reading or
decoding the file. The static controller now returns this body for text as well
as binary files. Pass an application-controlled path when building a file
response yourself. Use the static controller for paths that come from a URL.

Call `dream/http/error.shared_error_to_response` for a shared error. A retry
returns 503 with a nonnegative delay in seconds when the caller supplied one.

## Where to go next

- [Read request data safely](https://hexdocs.pm/dream/3.0.0/guides/request-data.html): query strings, `require_json` and forms with Dream 3.
- [Stream responses and uploads](https://hexdocs.pm/dream/3.0.0/guides/streaming.html): streamed uploads and the `Error` item.
- [Start, stop and troubleshoot the server](https://hexdocs.pm/dream/3.0.0/guides/operating.html): start errors, body limits and stopping.
- [Dream 3.0.0 release notes](https://github.com/TrustBound/dream/blob/3.0.0/releases/release-3.0.0.md): what is new, and why.
