# Changelog

All notable changes to Dream will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [3.0.0] - Unreleased

### Changed

- Run the release checks on main in a separate verification job. The publishing job checks the tag and commit again and records the checksum returned by Hex.
- For a documentation update, verify the version and tag on main before the protected job publishes the documentation.
- Run CI for pull requests to every branch.
- Refresh the example dependencies for the minimum standard library version and the updated Postgres and ETS APIs.

- Convert a Dream Errors failure with `dream/http/error.shared_error_to_response`. A retry gives 503 with a known delay in `Retry-After`.

### Breaking

- Handle `File(path)` when matching on response bodies. Static responses now leave bytes on disk and support binary assets.

- The HTTP convenience module moves to `dream/http/api`. See the
  [import and function table](docs/guides/upgrading-to-3.md#update-imports-and-handle-failures)
  for the routing, cookie, response, static file and server changes.
- Request body decoding distinguishes invalid UTF-8 from a failed read.
  Parameter access returns a typed HTTP error. WebSocket sends retain the
  socket failure, SSE writes report an event error and subscriber counts
  report timeouts explicitly. Convert failures with `dream/errors`.
- WebSocket callbacks take the connection last. The adapter runs upgrades
  from the final response after middleware. A custom adapter must handle
  the new `Upgrade` body.

- Each function that reads one property of a value starts with `get_`
  (naming rule 4.1), with no alias for the old name:
  - `cookie_name` is now `get_cookie_name`, and `cookie_value` is now
    `get_cookie_value`, in `dream/http/cookie`, `dream/http/transaction`
    and `dream/http/api`.
  - `get_cookie_value(cookies, name)` is now
    `get_cookie_value_by_name(cookies, name)`. The name `get_cookie_value`
    now reads the value of one cookie.
  - `header_name` is now `get_header_name`, and `header_value` is now
    `get_header_value`, in `dream/http/header`, `dream/http/transaction`
    and `dream/http/api`.
  - `params.field_optional` is now `params.get_optional_field`, also in
    `dream/http/api`.
  - `error.message` is now `error.get_error_message`.
  See step 16 of the
  [upgrade guide](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html).
- `server.new()` is now `server()`, with no alias. With the builder
  functions imported unqualified, a server starts as
  `server() |> router(app_router()) |> listen(3000)`. See the Migration
  Guide in `releases/release-3.0.0.md`.
- `Request.body` is now a `RequestBody`: `Text(String)`, `Bytes(BitArray)`
  or `Stream(Yielder(Result(BitArray, BodyReadError)))`, and the
  `Request.stream` field is gone. On
  a `route`, a valid UTF-8 body arrives as `Text` and any other body as
  `Bytes`; on a `route_stream`, the body arrives as `Stream`. A binary body
  used to arrive as `""`. See step 3 of the
  [upgrade guide](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html).
- Each item of a `Stream` body is a `Result`. When a read from the
  connection fails, the stream gives one `Error(MalformedBody)` item and then
  ends. Every reader of a `Stream` body must handle the `Error` item: the
  controller owns the answer. See step 3 of the [upgrade guide](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html).
- `Method` has three more variants: `Connect`, `Trace` and `Other(String)`.
  A `case` over every `Method` value needs three more branches.
  `parse_method` gives `Some(Connect)`, `Some(Trace)`, and
  `Some(Other(name))` for another valid method token. It gives `None` only
  for text that is not a method token. See step 5 of the [upgrade guide](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html).
- `validate_json` returns `Result(a, List(ValidationError))`: one error for
  each decode error, in the order of the decoder, or the one syntax error.
  It used to give only the first error. `require_json` joins the messages
  with `"; "`. See step 6 of the [upgrade guide](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html).
- `require_form` returns `BadRequest("Request body is not text")` for a body
  that is not text, and now also reads a `Stream` body.
- The router tries the next route when a route fits the start of a path but
  fails deeper down, so a wildcard route can now receive requests that got a
  404 before.
- The `Dream` type has a fourth type parameter, `router`: `NoRouter` before
  `router()`, and the `Router(context, services)` after it. The
  compiler now enforces the builder order: `context()` and `services()` come
  before `router()`, and `listen()` and `start_with_handle()` need a router.
  In Dream 2, `context()` and `services()` after `router()` dropped the router
  with no error, and `listen()` crashed at start, as it did with no router.
  `dream.get_router` and `dream.get_services` no longer return an `Option`,
  and `dream.create` takes the router state and the services without an
  `Option`. See step 4 of the [upgrade guide](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html).
- A request whose path matches a route, with a method that no route of that
  path has, gets `405 Method Not Allowed` with an `Allow` header that lists
  the methods of the path in alphabetical order, and the plain-text body
  `Method not allowed`. It used to get `404 Route not found`. A path that no
  route matches still gets `404`. `HEAD` and `OPTIONS` to a path with only
  a `GET` route get `405` too. `dream.route_request` gives the same answer.
  See step 12 of the [upgrade guide](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html).
- The WebSocket message `ConnectionClosed` is gone: it never arrived, and a
  close calls `on_close`. `dream_http_server` 2.0.0 removed the `Closed`
  and `Shutdown` messages that it came from. Delete the `ConnectionClosed`
  branch, and do its work in `on_close`. See step 7 of the [upgrade guide](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html).

- `server.listen()` returns `Result(Nil, actor.StartError)`. It still
  blocks when the server starts, and it returns the start error when the
  server cannot start. It used to panic. A `main` that ends with `listen()`
  does not compile: write `let assert Ok(Nil) =` in front of it, so a failed
  start still stops the program with a non-zero exit code. The examples, the
  README and the guides do this. See step 9 of the [upgrade guide](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html).
- `dream.get_server()` takes `risks_understood: RisksUnderstood`, a type with
  one value, in place of a `Bool`. A call with `False` used to panic. Now it
  does not compile. See step 10 of the [upgrade guide](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html).
- `servers/mist/response.convert()` takes the Mist request first, and it
  converts a `Stream` body too. It used to panic on a `Stream` body.
  `convert_stream()` is private. See step 10 of the [upgrade guide](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html).
- `Error` has a new variant, `Conflict(String)`, which gives `409`. A
  `case` over every `Error` value needs a `Conflict` branch. See step 11 of
  the [upgrade guide](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html).
- `src/` has no `panic` and no `let assert`.

### Added

- The README and the docs index say that Dream runs on the Erlang target
  only. JavaScript support is planned for a future release.
- `router.scope(path:, with:, routes:)` adds every route of a second router
  under a path prefix. `with` runs before the route's own middleware, and its
  `next` can take a different context type, so controllers in the scope can
  get, for example, a context with the signed-in user. Use `path: ""` to group
  routes with no prefix. Scoped routes give the same `404` and `405` answers as
  other routes and keep their streaming flag. A later route with the same
  method and path replaces an earlier one.
- `server.shutdown_gracefully(handle, within: milliseconds)` stops a server and
  lets its running requests finish first. The server refuses new
  connections and closes idle keep-alive connections at once. Each running
  request gets its full response with `connection: close`. When the time
  ends, the server closes the requests that still run.
- A server that `listen` started drains on `SIGTERM` before the Erlang VM
  stops, so a deploy no longer cuts off running requests. Before this, the
  VM closed the running requests at once.
- `server.shutdown_timeout(app, milliseconds)` sets how long the drain on
  `SIGTERM` waits. The default is 30 seconds, the time that Kubernetes waits
  after `SIGTERM`. `dream.set_shutdown_timeout` and
  `dream.get_shutdown_timeout` are for server adapters.
- `error.Conflict(String)` for `409 Conflict`: a request that clashes with
  the current state of a resource, such as a unique value that is already
  taken or an edit against a stale version.
- `router.get_allowed_methods(router, request)` gives the methods of the routes
  that match the path of a request, in alphabetical order.

- `require_json(request, decoder)` reads a JSON body, decodes it and returns
  `BadRequest` with the reason when a step fails.
- `get_body_as_string(request)` returns the body as text, or a typed `BodyTextError`.
- `BodyReadError` in `dream/http/request`, with the one cause the server
  reports: `MalformedBody`.
- `broadcaster.count_subscribers`.

- `server.tls(certfile:, keyfile:)` serves HTTPS. Clients that ask for
  HTTP/2 in the TLS handshake (ALPN), such as browsers, get HTTP/2, and the
  rest get HTTP/1.1. A missing certificate or key file is a start error.
  Server adapters read the setting with `dream.get_tls`.
- New guide: `docs/guides/http2.md`.
- Six new task guides, each with a tested example app: "Load configuration
  and fail early" (`examples/configuration`), "Call another API from a
  controller" (`examples/outbound_http`), "Add a cache and a rate limit"
  (`examples/cache` and `examples/rate_limiter`), "Run background work"
  (`examples/background_work`), "Test a Dream app against a fake API"
  (`examples/fake_api`) and "Add search to a Dream app" (`examples/search`,
  with `dream_opensearch` 4.0.0 and recorded OpenSearch calls).
- Every guide starts with a breadcrumb: README > Guides > the title of the guide.
- The `rate_limiter` example counts each request with the atomic
  `helpers.increment` of `dream_ets`, sends an exact `Retry-After`, deletes
  the rows of ended windows, and has unit tests with a fixed clock.
- The guides are rewritten as task guides: 14 guides in `docs/guides/`, each
  with numbered steps, the real answers of an example server, failure
  cases, a test with its real report, and common pitfalls. New:
  `getting-started.md`, `routing.md`, `request-data.md`, `responses.md`,
  `database-api.md`, `api-patterns.md` and `operating.md`. The quickstart,
  the four `docs/learn/` lessons and the authentication, controllers and
  models, file uploads, multiple formats, operations, REST API and
  streaming quick reference pages are folded into them; the streaming
  recipes are in `docs/reference/streaming-api.md`.
- The `simple` example shows path parameters, the query string, JSON
  validation that reports every error, forms, cookies, redirects, a CSV
  download, a `PURGE` route and a body limit. The example READMEs' request
  scripts also run the failure cases that the guides show.
- Every code block in the guides, READMEs, doc comments and SECURITY.md
  comes from a tested snippet, with a "tested snippet" badge that links to
  it.
- The SSE and WebSockets guides test the reader's handlers with no server,
  and show the real report. The folder trees of the example READMEs and the
  contributing guides are the real output of `find`, which the integration
  run compares.
- Every public function has a tested example in its doc comment: 51
  functions got a new one, so all 138 have one. Every public type and
  constant has a doc comment.
- `make check-snippets` checks that every Gleam code block in the docs has
  a heading with the badge and matches its snippet file. It runs in the
  pre-commit hook, in CI, and before every publish.
- Every other code block of the docs is proven too: commands are lines of
  scripts that CI or a test runs, output is a file that a test compares
  with the real output, and files are copies of the files that the tests
  and CI use. The integration run of each example runs the commands of its
  README. New `examples/deployment` (Dockerfile and Compose file of the
  deployment guide, built by `make test-docker`), `scripts/check.sh`,
  `scripts/ci-integration.sh`, `scripts/test-integration.sh`,
  `scripts/check-templates.sh`, `scripts/test-tasks.sh` and
  `scripts/install-matcha.sh`. CI runs them: the unit job runs
  `scripts/check.sh`, the integration job `scripts/ci-integration.sh`, and
  new jobs run `make check-templates`, `make test-docker` and
  `make test-tasks`.
- The snippet check moved to the [`dream_snippets`](https://github.com/TrustBound/dream_snippets) package.
- Each example in the README has a "read guide" badge that links to the
  docs section that shows the same example. The guides in `docs/guides/`
  are also pages on HexDocs.

### Changed

- Use the [requirements from Rangefinder](COMPATIBILITY.md). The minimum
  versions rise for `gleam_erlang`, `gleam_json`, `gleam_stdlib`, `gleam_time`
  and `simplifile`. Earlier versions of `marceau` also passed. The tests
  include the development packages. The Git dependency on Dream Postgres
  was held at the same commit throughout the trials.
- The examples, the guides and Dream's dev dependencies use the newest
  Dream packages: `dream_postgres` 3.0 (with its own driver, so
  `dream_postgres_client` is gone), `dream_test` 3.1, `dream_errors` 2.0,
  `dream_ets` 3.1, `dream_opensearch` 4.1 and `dream_http_client` 6.1. The
  database examples generate their queries with `dream_model` and run their
  migrations with `dream_migrate`, in place of `dream_sql_generator` and
  `cigogne`. Until these versions are on Hex, each is a Git dependency at
  the tip of its release branch; the release sets them back to Hex ranges.

- Dream's Mist server adapter now uses `dream_http_server` (mist 6.0.3 plus
  our fixes) and, through it, `dream_socket_server` (glisten 9.0.1 plus a
  socket buffer fix), in place of a git fork of mist, so Dream can be
  published to Hex. The fixes make HTTP/2 work for requests with bodies, large responses,
  server-sent events, chunked and file responses, bound memory for slow
  clients, and answer bad input with the errors the HTTP/2 specification
  asks for. The two packages keep the module names `mist` and `glisten`, so
  a project must not depend on both Dream and the `mist` or `glisten` Hex
  packages; run `gleam deps update dream` once if an existing lock file
  still lists them. See `docs/contributing/http-server-packages.md`.
- Dream requires `dream_http_server` `>= 2.1.0 and < 3.0.0`, and so
  `dream_socket_server` 1.0.1.
- The Dockerfile of `examples/deployment` has two stages: the Gleam image
  runs `gleam export erlang-shipment`, and `erlang:29.1.1-alpine` runs the
  shipment's `entrypoint.sh`. The image is 89.6 MB for arm64, down from 128 MB. The
  migration service of its Compose file uses the build stage. Its
  `.dockerignore` lets `build/packages` into the image.
- Updated mist streaming adapter to use actor-based `mist.chunked()` API
  instead of the removed `mist.Streaming` response variant. The public builders are now
  `create_stream_response` and `create_sse_response`.
- The modules moved to their own repositories, with their own releases:
  [dream_config](https://github.com/TrustBound/dream_config),
  [dream_ets](https://github.com/TrustBound/dream_ets),
  [dream_http_client](https://github.com/TrustBound/dream_http_client),
  [dream_json](https://github.com/TrustBound/dream_json),
  [dream_mock_server](https://github.com/TrustBound/dream_mock_server),
  [dream_opensearch](https://github.com/TrustBound/dream_opensearch) and
  [dream_postgres](https://github.com/TrustBound/dream_postgres).

### Fixed

- Chunked streaming responses over HTTP/1.1 no longer send a stray
  `500 Internal Server Error` after the body when the stream finishes before
  mist hands the socket to the chunk actor. The first drain message is now
  sent only after `mist.chunked()` has returned, so a keep-alive client no
  longer reads that 500 as the answer to its next request.
- Over HTTP/1.1 the connection stays open for the next request after a
  streamed response or an event stream. The server used to close it with no
  `connection: close` header, so a client that kept the connection got no
  answer to its next request. An event stream is now sent with chunked
  transfer encoding.
- Over HTTP/1.1 a request with a `connection: close` header gets
  `connection: close` in the response, and the server closes the connection
  after it. The server used to answer `connection: keep-alive` and hold the
  connection open for 10 seconds.
- `server.stop` stops the server from any process, and returns after the
  server is down. It used to do nothing unless the starting process called
  it.
- The broadcaster removes a subscriber when the subscribing process stops.
- A form field, query parameter or cookie value that contains `=` is kept.
  It used to be dropped or empty.
- Parameter and variable names in `src/` use full words. No labelled
  argument changed.
- A cookie `Expires` is written as an HTTP date (`Tue, 14 Nov 2023 22:13:20 GMT`), not as a number of seconds.
- `remote_address` gives the real IPv6 client address in RFC 5952 form. It used to be `::1` for every IPv6 client.
- A streamed request body that breaks before its end gives the controller one `Error(MalformedBody)` item, and then the stream ends. It used to end like a complete body.
- CONNECT, TRACE and every other method keep their name. They used to become `Get`, so `PURGE /` and `TRACE /` ran the `GET /` controller. They now get the route of their method, `405 Method Not Allowed` when the path has routes of other methods, or `404 Route not found`.
- `static.serve` sends binary files with their exact bytes. It used to answer 404 for each file that is not UTF-8.
- The `static` directory listing escapes file names and the request path, and percent-encodes each link.
- A buffered body over `max_body_size` gets `413 Content Too Large` with the plain-text body `Request body too large` (RFC 9110, section 15.5.14). It used to get `400 Bad Request` with an empty body. A chunked HTTP/1.1 body over the limit used to reach the controller; the server now stops reading it at the limit. A body that cannot be read still gets `400`, now with the plain-text body `Request body could not be read`.
- `get_int_param` and `get_string_param` (in `dream/http/request` and `dream/http/transaction`), and so `require_int` and `require_string`, give `Missing required path parameter: <name>` for a missing parameter, the message of `get_param`. They used to give `Missing <name> parameter`.
- The `tasks` example: Enter in a task title saves the title and opens a new editor (htmx 2 refused the save, which had no target). The due date of the editor is saved. A Delete button removes the task or the project from the page (htmx 2 does not swap a `204` answer by default). The title of a new task has the focus. `make e2e-test` stops its server; it used to leave it running on port 3000. The Cypress tests empty the tables with `make db-clear` before each test, and match the editor of the app; 26 of them pass.
- Over HTTP/1.1, after an answer to a request whose body Dream did not read
  to its end (`404`, `405`, `413`, or a `route_stream` controller that did
  not read the stream), the server sends `connection: close` and closes the
  connection. It used to read the body as the next request, so a body that
  held a second request got an answer (request smuggling). The fix is in
  `dream_http_server` 2.0.0; Dream's tests send the attack through a real
  server.
- `examples/deployment` stops on `SIGTERM`: the Erlang VM is the first
  process of the container. Under `CMD ["gleam", "run"]`, `docker stop`
  waited 10 seconds and killed the container (exit status 137). Now it
  takes about 0.2 seconds, with exit status 0.
- `make test-docker` asks Hex for nothing in the image build. The test copy
  of the manifest pointed only one of its two `dream` lines at the copy of
  Dream, and had no fingerprint of Dream's `gleam.toml`, so each cold build
  resolved versions against the Hex API with no key. The script now
  downloads the packages on the host and builds the image with no network.
- `make test-docker` removes the images that it builds. Each run used to leave two images named after its temporary folder.
- The `database`, `tasks` and `multi_format` examples answer `Unauthorized`, `Forbidden` and `UnprocessableContent` with `401`, `403` and `422`, not `400`.

### Testing

- Run `make test-example-contracts` to check the public behavior of all
  example apps and the integration bridge. The command starts disposable
  PostgreSQL and OpenSearch services via Docker.

- CI and the publish workflows use Gleam 1.19.2. Dream and the
  examples build and pass their tests on Gleam 1.19.2.
- Dream's tests and its testing guides use `dream_test` 3.0.0.
- No test sleeps to wait for a result. The server tests wait for a message
  from the controller, a monitor, or a socket read with a timeout. The
  graceful stop tests hold a request until the server drains its
  connection, so they do not depend on timing.
- `gleam test` now measures the line coverage of `src/`. The run fails when
  coverage is below 100%. CI checks first that the BEAM supports native
  coverage. The README shows a coverage badge.
- 1178 tests run, 0 failed, in about 15 seconds (Apple M1 Max, OTP 29, Gleam
  1.19.2, `gleam test`). The same run passed 12 times in a row. Line coverage of `src/` is 1128 of 1128 lines (100%). The snippet check finds 676 Gleam code blocks and 1 diff block, proves 58 file blocks, 148 command blocks and 105 output blocks, and counts 40 illustrations, with no problems. The integration tests run
  eleven examples, ten of them over HTTP/1.1 and over HTTP/2 with TLS.
  `make test-tasks` passes 26 scenarios over each protocol and 26 Cypress
  tests in about 90 seconds; `make test-docker` takes about 29 seconds, and
  checks that the app stops on `SIGTERM` with exit status 0.

## [2.4.1] - 2026-03-11

### Fixed

- **SSE middleware header preservation** — `upgrade_to_sse` now defers the Mist SSE upgrade until after middleware has run, so CORS, security, and other middleware-applied headers are included in the SSE response. Previously, the upgrade happened inside the controller before middleware could modify the response, causing headers like `Access-Control-Allow-Origin` to be silently discarded.

## [2.4.0] - 2026-03-10

### Added

**Server-Sent Events (SSE) Module**

- Added `dream/servers/mist/sse` module with dedicated OTP actor-backed SSE connections
- `SSEConnection` opaque type for sending events to connected clients
- `Event` opaque type with builder pipeline: `event`, `event_name`, `event_id`, `event_retry`
- `Action(state, message)` type for controlling SSE actor lifecycle
- `upgrade_to_sse` function following the same stash-and-upgrade pattern as WebSockets
- `send_event` function for pushing events to clients
- `continue_connection`, `continue_connection_with_selector`, and `stop_connection` action helpers
- Follows Dream's "no closures" rule with explicit `dependencies` parameter

**SSE Example Application**

- Added `examples/sse/` with a ticker endpoint demonstrating real-time event streaming
- Integration tests using Cucumber/Gherkin with HTTPoison async streaming
- Scenarios covering SSE headers, event streaming, named events with IDs, and stall verification

**SSE Documentation**

- Added comprehensive `docs/guides/sse.md` covering concepts, lifecycle, event builders, broadcasting, and client-side `EventSource` usage
- Updated `docs/reference/streaming-api.md` with full `upgrade_to_sse` API reference
- Updated `docs/guides/streaming.md` to direct users to the new SSE guide

**Testing**

- Added `test/dream/servers/mist/sse_test.gleam` unit tests for event builders and action wrappers
- Added `test/snippets/` directory with tested code snippets from SSE documentation
- Added `test/snippets_test.gleam` to run documentation snippet tests

### Deprecated

- `response.sse_response` is deprecated — it uses chunked transfer encoding which stalls after a few events due to yielder blocking in the mist handler process's mailbox. Use `dream/servers/mist/sse.upgrade_to_sse` instead, which spawns a dedicated OTP actor with its own mailbox.

## [2.3.3] - 2026-03-07

### Fixed

- Fixed multiple `Set-Cookie` headers being collapsed into a single header during mist response conversion
- `set_header` (which replaces) was used for all headers including `Set-Cookie`, but RFC 6265 requires each cookie to be sent as a separate `Set-Cookie` header
- `add_header` now uses `prepend_header` (which allows duplicates) for `set-cookie` headers, matching the Gleam standard library's own `set_cookie` convention
- Browsers that received responses with multiple cookies now correctly receive all cookies instead of only the last one

### Added

- Added `count_mist_headers` test matcher for verifying header counts by name
- Added `extract_all_mist_header_values` test matcher for extracting all values of a header
- Added 7 tests covering multiple `Set-Cookie` header behavior (RFC 6265 compliance)

## [2.3.2] - 2026-02-04

### Added

- Added `setup-integration-dbs` Makefile target to mirror CI database setup locally

### Fixed

- Server startup now fails fast with a clear error when the port is already in use
- Thanks to [daniellionel01](https://github.com/daniellionel01) for reporting the issue

## [2.3.1] - 2025-12-13

### Added

- Added `teapot` (418) HTTP status constant for semantic readability (RFC 2324)

## [2.3.0] - 2025-12-01

### Changed

**Test Framework Migration**

- Replaced `gleeunit` with `dream_test` for BDD-style testing with process isolation
- Migrated to `describe`/`it` blocks with AAA (Arrange-Act-Assert) pattern
- Added 21 custom matchers in `test/matchers/` for cleaner assertions
- Added reusable test fixtures in `test/fixtures/` (request, response, handler, hooks)
- All 239 tests now run with process isolation, lifecycle hooks, and parallel execution

### Fixed

**Router Parameter Ordering**

- Parameters are now returned in path order instead of reversed
- Routes like `/users/:user_id/posts/:post_id` now correctly return `[("user_id", "1"), ("post_id", "2")]`
- Previously returned parameters in reverse order due to double list reversal

**Extension Pattern Matching**

- Added `LiteralExtension` segment type for patterns like `/products.{json,xml}`
- Extension patterns now correctly match paths like `/products.json` and `/products.xml`
- Previously these patterns were treated as literal strings and didn't match

### Documentation

- Rewrote `docs/guides/testing.md` for `dream_test` framework
- Rewrote `docs/contributing/testing.md` with contributor guidelines
- Updated `docs/guides/streaming.md` and `docs/guides/streaming-quick-reference.md` test examples

### Internal

- Removed `gleeunit` dependency
- Added `dream_test >= 1.0.3` and `dream_http_client >= 2.1.1` as dev dependencies
- Benchmark tests now use `dream_test` process isolation with self-identifying output

## [2.2.0] - 2025-11-25

### Added

**WebSocket Support**

- Added WebSocket support via `dream/servers/mist/websocket` module
- Server-agnostic WebSocket API that abstracts away Mist implementation details
- Support for text messages, binary messages, custom messages, and connection lifecycle
- Complete WebSocket chat example with comprehensive documentation
- Integration tests using Cucumber/Gherkin for WebSocket functionality
- WebSocket abstraction prevents vendor lock-in - users never see Mist types

**Pub/Sub Broadcasting Service**

- Added `dream/services/broadcaster` module for publish/subscribe messaging
- Generic OTP actor-based broadcaster for fan-out messaging to multiple consumers
- Type-safe message distribution with automatic subscriber cleanup
- Integrates seamlessly with WebSocket connection selectors
- Suitable for chat rooms, notifications, live updates, and general pub/sub patterns

**Dream Type Accessors**

- Added public accessor functions for Dream instance configuration:
  - `dream.get_router()` - Get configured router
  - `dream.get_context()` - Get configured context
  - `dream.get_services()` - Get configured services
  - `dream.get_max_body_size()` - Get max body size limit
  - `dream.get_bind_interface()` - Get configured bind interface
  - `dream.get_server()` - Get underlying server (requires `risks_understood: True`)

### Changed

**Dream Type Encapsulation**

- Made `Dream` type opaque to hide internal server implementation details
- Prevents users from depending on Mist types in their code
- All construction now uses `dream.create()` with labeled arguments
- Internal accessor functions provide controlled access to Dream state

**Server Configuration**

- Default `max_body_size` changed from effectively infinite (max_int64) to sensible 10MB (10,000,000 bytes)
- `bind()` configuration now persists through `listen()` calls (previously was lost)

### Fixed

- Fixed `bind()` configuration being discarded when calling `listen()` - configuration now properly applied
- Fixed Mist and Glisten type leaks in WebSocket API - all types now abstracted through Dream types
- Fixed WebSocket error types - replaced `glisten.SocketReason` with Dream's own `SendError` type

### Documentation

**Beginner-Friendly Documentation Overhaul**

- Standardized terminology and code examples across all documentation files (~830 additions, ~374 deletions)
- Updated quickstart guide, learning tutorials, and all major guides for consistency
- Fixed inconsistencies in streaming API documentation and architecture docs
- Enhanced example READMEs (rate_limiter, static, streaming_capabilities) with better patterns
- Aligned all code examples to match actual implementation patterns
- Improved clarity for newcomers learning Dream's patterns and conventions

**WebSocket Documentation**

- Added comprehensive WebSocket chat example with 1,270+ line README
- Complete architectural overview with data flow diagrams
- Step-by-step walkthrough of WebSocket lifecycle and message handling
- Line-by-line explanation of frontend JavaScript and CSS implementation
- Documentation on Dream's no-closure pattern and server-agnostic design
- Deep dive into pub/sub broadcaster service usage
- Troubleshooting guide and common patterns for WebSocket applications
- When to use (and not use) WebSockets vs. alternatives
- Building your own WebSocket app guide from scratch
- 9 comprehensive Cucumber/Gherkin integration test scenarios
- Full CI/CD pipeline integration for WebSocket tests

## [2.1.0] - 2025-11-24

### Added

**New Module: dream_mock_server 1.0.0**

- General-purpose HTTP mock server for testing HTTP clients
- Provides both streaming and non-streaming endpoints
- Programmatic control with `start(port)` and `stop(handle)` functions
- Non-streaming endpoints:
  - `GET /` - Info page with endpoint documentation
  - `GET /get` - Simple GET endpoint echoing query parameters
  - `POST /post` - POST endpoint echoing request body
  - `GET /status/:code` - Returns specified HTTP status code
  - `GET /json` - Returns sample JSON response
  - `GET /text` - Returns plain text response
  - `GET /uuid` - Generates and returns UUID
  - `GET /large` - Returns large response (1MB) for testing memory handling
  - `GET /empty` - Returns empty response body
  - `GET /slow` - Delayed response (2 seconds) for timeout testing
- Streaming endpoints:
  - `GET /stream/fast` - 10 chunks at 100ms intervals
  - `GET /stream/slow` - 5 chunks at 2s intervals
  - `GET /stream/burst` - Random burst pattern (5-10 chunks, 100-500ms delays)
  - `GET /stream/huge` - 100 chunks for memory/performance testing
- Comprehensive integration tests using Cucumber
- Full HexDocs documentation

**dream_http_client 2.0.0 - Message-Based Streaming**

- Added message-based streaming API with `stream_messages()` for OTP actors
- Added `StreamMessage` type with `StreamStart`, `Chunk`, `StreamEnd`, `StreamError`, and `DecodeError` variants
- Added `RequestId` opaque type for stream identification
- Added `select_stream_messages()` for OTP selector integration
- Added `cancel_stream()` for canceling active streams
- Added configurable request timeout via `client.timeout(request, milliseconds)` builder
- Added unit tests for malformed header handling
- Added unit test for `timeout()` builder function
- Configurable test port via `MOCK_SERVER_PORT` environment variable
- All tests now use `dream_mock_server` instead of external dependencies
- Consolidated `fetch` and `stream` modules into unified `client` module
- Improved error handling with detailed error messages throughout
- All errors now include underlying decode errors instead of being discarded
- Removed all `panic` calls in favor of graceful error returns

**Documentation**

- Added `CONTRIBUTING.md` with quick start guide and links to detailed docs
- Added `CODE_OF_CONDUCT.md` based on Contributor Covenant 2.1
- Added `SECURITY.md` clarifying Dream's security responsibilities as a library
- Added GitHub issue templates for bug reports and feature requests
- Added GitHub pull request template
- Moved `TESTING.md` to `docs/contributing/testing.md`
- Updated architecture documentation with correct `dream_http_client` API details
- Added "About Dream" section in CONTRIBUTING.md explaining TrustBound's role

### Changed

**dream_http_client 2.0.0 - BREAKING CHANGES**

- **BREAKING**: Consolidated modules - `fetch.request()` → `client.send()`, `stream.stream_request()` → `client.stream_yielder()`
  - **Migration**: Change `import dream_http_client/fetch` to `import dream_http_client/client` and use `client.send()`
  - **Migration**: Change `import dream_http_client/stream` to `import dream_http_client/client` and use `client.stream_yielder()`
- **BREAKING**: `stream_yielder()` now returns `yielder.Yielder(Result(BytesTree, String))` instead of `yielder.Yielder(BytesTree)`
  - **Migration**: Wrap your chunk processing in a `case` expression to handle `Ok(chunk)` and `Error(reason)`
- **BREAKING**: Added `DecodeError` variant to `StreamMessage` type
  - **Migration**: Update pattern matches on `StreamMessage` to handle `DecodeError` or use a catch-all pattern
- Refactored FFI boundary: Erlang now handles all raw `httpc` message parsing and normalization
- Gleam client receives clean, simplified data structures from FFI
- Flattened nested `case` expressions throughout codebase for better readability
- Improved error messages to be more actionable and user-friendly
- All timeout values now configurable (default 600 seconds if not specified)

### Fixed

**dream_http_client 2.0.0**

- Fixed `send()` to use synchronous `httpc` mode for non-streaming requests
- Previously used streaming mode which couldn't handle `Content-Length` responses
- Fixed `stream_yielder()` and `stream_messages()` to correctly include port in URLs
- Fixed message routing in streaming mode to send to correct process
- Fixed `decode_headers()` error handling to propagate failures instead of hiding them
- Removed all instances of error discarding (no more `Error(_)` or `let _ = error`)
- Fixed `RequestId` handling during FFI corruption (now returns `DecodeError` variant)

### Acknowledgements

Special thanks to **Louis Pilfold** for bringing to our attention that the HTTP client did not support message-based streaming for OTP actors, which led to the comprehensive overhaul in this release.

## [2.0.0] - 2025-11-23

### 🚨 Breaking Changes

**Router API Change**

- Changed `router` from a constant to a function: `router()`
  - **Migration:** Change all `router` references to `router()` in your code
  - **Reason:** Radix trie implementation requires runtime initialization with `dict.new()`
  - **Impact:** All routers in examples and applications must be updated

**Default Context and Services**

- `server.new()` now defaults to `EmptyContext` and `EmptyServices` instead of requiring `AppContext`
  - **Migration:** Remove unnecessary `context()` and `services()` calls if you don't need custom context/services
  - **Impact:** Simplified API for applications that don't require per-request context
  - **Note:** Applications using custom context/services are unaffected

### Added

**Radix Trie Router**

- Complete router rewrite using radix trie data structure for O(path depth) performance
  - Replaces linear search O(N routes) with O(path depth) lookup
  - Benchmarks show 241x faster for first route match, 1353x faster for route-not-found cases
  - Consistent ~1.3-1.5μs lookup time regardless of route count (100 or 1000 routes)
- New modules:
  - `dream/router/trie` - Radix trie implementation with comprehensive inline documentation
  - `dream/router/parser` - Path pattern parser for converting string paths to segments
- Parameter name remapping support for routes sharing parameter positions
  - Routes like `/users/:id` and `/users/:user_id/posts` now work correctly
  - Original parameter names preserved per-route, remapped after lookup
- Extension stripping for content negotiation
  - Routes without explicit extensions (e.g., `/products`) now match paths with extensions (e.g., `/products.json`)
  - Controllers can use `param.format` for content type detection
  - Explicit extension patterns (e.g., `*.{jpg,png}`) take precedence
- Comprehensive test suite:
  - 62+ router unit tests covering all pattern types and edge cases
  - Performance benchmark tests comparing radix trie vs linear router
  - Extension stripping tests for literal routes, parameter routes, priority, and edge cases
  - Parameter remapping tests with multiple params and wildcards

**Context Improvements**

- Added `EmptyContext` type for applications that don't require per-request context
- `server.new()` now defaults to `EmptyContext` and `EmptyServices`
  - No need to call `.context()` or `.services()` for simple applications
  - Custom context/services still supported via `.context()` and `.services()` builder methods
- Updated all example applications to use simplified API where appropriate

**Documentation Updates**

- Added radix trie performance information to quickstart and concepts documentation
- Added type-safety trade-off explanation with link to Discussion #15
- Updated all documentation from `router` constant to `router()` function
- Added comprehensive comments to README example explaining middleware and controller patterns
- Updated all examples to use full parameter names (`request`, `context`, `services`) instead of abbreviations
- Fixed inline documentation examples to use correct builder patterns and unqualified imports
- Updated all context/services documentation to reflect new defaults

### Changed

**Router Implementation**

- `Router` type now holds `trie.RadixTrie` instead of `List(Route)`
- Route insertion now happens via radix trie instead of list append
- Route lookup uses trie traversal with parameter extraction and remapping
- Removed deprecated builder pattern functions (`method()`, `path()`, `controller()`, `middleware()`)
- Removed deprecated `match_path()` function
- Anonymous functions extracted to named helpers throughout router module

**Code Quality**

- Eliminated all nested `case` statements across codebase
  - `dream/http/transaction`: Refactored `get_header` and `get_cookie` to use recursive helpers
  - `dream/servers/mist/handler`: Extracted anonymous function to `create_request_handler`
  - `dream/router`: Extracted anonymous function to `apply_middleware_to_controller`
- Removed all anonymous functions by extracting to named helpers
- Fixed all compiler warnings (unused imports, redundant tuples, unused arguments)

**Example Applications**

- Updated all 8 example applications to use `router()` function
- Simplified example code by removing unnecessary `context()` and `services()` calls
- Updated controller and middleware signatures to use full parameter names
- Fixed PostgreSQL port standardization (all examples use port 5435)
- Improved Makefiles with Docker availability checks and better error handling

**Internal Architecture**

- Added `dream.execute_route()` function to centralize route execution logic
- Handler now passes extracted parameters directly to `execute_route()` (avoids redundant lookups)
- Removed redundant `set_params()` calls in handler

### Fixed

- Multi-wildcard routes now correctly match zero segments (e.g., `/public/` matches `/public/**filepath`)
- Extension stripping preserves original parameter values for format detection
  - `/products/:id` matching `/products/1.json` now correctly extracts `id=1.json` with `format=json`
- Parameter name consistency when routes share parameter positions
- Database example integration tests (parameter flow fixed)
- Multi-format example PostgreSQL connection (port mismatch resolved)
- All compiler warnings resolved (unused imports, redundant code, unused arguments)

### Performance

- Router lookup improved from O(N routes) to O(path depth)
- Benchmarks (100 routes):
  - First route: 0.56μs (was 135μs) - 241x faster
  - Middle route: 1.44μs (was 70μs) - 49x faster
  - Last route: 1.35μs (was 7.3μs) - 5.4x faster
  - Not found: 1.85μs (was 2500μs) - 1353x faster

### Migration Guide

**1. Update router references:**

```gleam
// Before (v1.x)
import dream/router.{router}
let app_router = router |> route(...)

// After (v2.0)
import dream/router.{router}
let app_router = router() |> route(...)
```

**2. Simplify server setup (optional):**

```gleam
// Before (v1.x)
server.new()
|> context(AppContext(request_id: "..."))
|> services(EmptyServices)
|> router(app_router)

// After (v2.0) - if you don't need custom context/services
server.new()
|> router(app_router)
```

**3. Update imports if using `AppContext`:**

```gleam
// Before (v1.x) - AppContext was the default
import dream/context.{AppContext}

// After (v2.0) - EmptyContext is the default, import AppContext if needed
import dream/context.{type AppContext, new_context}

server.new()
|> context(new_context("req-123"))  // Explicit context needed
```

### Acknowledgments

Special thanks to [Louis Pilfold](https://github.com/lpil) for suggesting the radix trie approach that made this performance breakthrough possible.

## [1.0.2] - 2025-11-21

### Changed

- Completely refactored README for better accessibility and clarity
  - Reduced from 520 lines to ~130 lines for better scannability
  - Added zero-knowledge friendly introduction explaining what Dream, Gleam, and BEAM are
  - Included complete working example with line-by-line explanations
  - Moved detailed technical content to standalone documentation files
- Added new documentation files:
  - `docs/concepts/how-it-works.md` - Request flow explanation
  - `docs/concepts/project-structure.md` - Project organization guide
  - `docs/concepts/patterns.md` - Operations and multi-format patterns
  - `docs/reference/why-beam.md` - BEAM runtime explanation
- Updated documentation index to include new concept documentation
- Fixed terminology: clarified distinction between "controller" (module) and "controller action" (function)
- Added HexDocs documentation badges to all module README files (dream_config, dream_ets, dream_http_client, dream_json, dream_opensearch, dream_postgres)

## [1.0.1] - 2025-11-22

### Fixed

- Fixed logo display on hex.pm by using full GitHub URLs instead of relative paths in README files
- Added Dream logo to all module README files (dream_config, dream_ets, dream_http_client, dream_json, dream_opensearch, dream_postgres)

## [1.0.0] - 2025-11-21

### Added

- Initial stable release to Hex.pm
- All modules published as separate packages (dream_config, dream_http_client, dream_postgres, dream_opensearch, dream_json, dream_ets)

## [0.1.0] - 2025-11-19

### Added

- Unified error handling with `dream.Error` type across framework and applications
- Parameter validation functions: `require_int`, `require_string`, `require_form`, `require_field`, `require_field_int`
- Consolidated HTTP imports via `dream/http` module re-exporting all HTTP utilities
- Comprehensive MVC architecture documentation
- Modules ecosystem documentation (dream_postgres, dream_http_client, dream_opensearch, dream_config, dream_json, dream_ets)
- Operations pattern guide for complex business logic
- API stability documentation
- Enhanced controllers-and-models guide with more examples
- Multi-format response patterns documentation

### Changed

- Parameter validation functions renamed from `get_*` to `require_*` for semantic clarity
- All documentation updated to use consolidated `dream/http` imports
- Error handling unified across framework - models, controllers, and operations all use `dream.Error`
- Documentation examples updated to use flat `use` chains instead of nested `case` statements
- Response helpers pattern documented and standardized across examples

### Fixed

- Nested case statements removed from parameter validation functions
- Documentation cross-references verified and corrected
- Import patterns standardized across all documentation

## [0.0.1] - 2025-11-06

### Added

- Initial release
- Mist HTTP server adapter
- Builder pattern for server, router, and HTTP client
- Path parameter extraction with PathParam type
- Wildcard routing patterns (single `*` and multi `**` segment matching)
- Middleware support with chaining
- Custom context system
- PostgreSQL support via Pog
- JSON validation utilities
- HTTP client with streaming and non-streaming modes
- Static file serving controller
- Complete documentation restructure
- Getting Started guide
- Tutorials for routing, database, authentication, HTTP client, and multi-format responses
- Guides for controllers/models, middleware, testing, deployment, and database
- Reference documentation for architecture and design principles
- Examples overview documentation
- Example applications (simple, database, custom_context, singleton, static, multi_format, streaming)

### Changed

- Documentation moved from `documentation/` to `docs/`
- Examples restructured as standalone Gleam projects with integration tests
- All code examples now include proper imports
- Improved documentation tone and consistency

[Unreleased]: https://github.com/TrustBound/dream/compare/3.0.0...HEAD
[3.0.0]: https://github.com/TrustBound/dream/compare/2.4.1...3.0.0
[2.4.1]: https://github.com/TrustBound/dream/compare/2.4.0...2.4.1
[2.4.0]: https://github.com/TrustBound/dream/compare/v2.3.3...v2.4.0
[2.3.3]: https://github.com/TrustBound/dream/compare/v2.3.2...v2.3.3
[2.3.2]: https://github.com/TrustBound/dream/compare/v2.3.1...v2.3.2
[2.3.1]: https://github.com/TrustBound/dream/compare/v2.3.0...v2.3.1
[2.3.0]: https://github.com/TrustBound/dream/compare/v2.2.0...v2.3.0
[2.2.0]: https://github.com/TrustBound/dream/compare/v2.1.0...v2.2.0
[2.1.0]: https://github.com/TrustBound/dream/compare/v2.0.0...v2.1.0
[2.0.0]: https://github.com/TrustBound/dream/compare/v1.0.2...v2.0.0
[1.0.2]: https://github.com/TrustBound/dream/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/TrustBound/dream/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/TrustBound/dream/compare/v0.1.0...v1.0.0
[0.1.0]: https://github.com/TrustBound/dream/compare/v0.0.1...v0.1.0
[0.0.1]: https://github.com/TrustBound/dream/releases/tag/v0.0.1
