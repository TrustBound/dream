# Architecture Reference

**A technical overview of how Dream works. For when you need to understand the internals.**

Dream is a composable library built on simple principles: builder patterns, explicit dependencies, and no magic.

## Core Components

### 1. Router

The router matches HTTP requests to controllers.

`Router(context, services)` is an opaque type. Inside, it is a radix trie of routes. You build it with `router()` and `route()`, and you do not read its fields. Each controller has the type `fn(Request, context, services) -> Response`:

#### Typed controllers <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_router.gleam#L15-L29"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn show_home(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_text_response(ok, "Home")
}

pub fn create_user(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_text_response(created, "User created")
}
```

**Builder pattern:**

#### Build a router <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_router.gleam#L43-L49"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_router() -> Router(EmptyContext, EmptyServices) {
  router()
  |> route(method: Get, path: "/", controller: show_home, middleware: [])
  |> route(method: Post, path: "/users", controller: create_user, middleware: [
    require_token,
  ])
}
```

**Path parameters:**

Paths like `/users/:id/posts/:post_id` are parsed into patterns. Parameters are extracted and validated via `require_int(request, "id")` or `require_string(request, "id")`, which return `Result` types for safe error handling.

**Parameter Validation:** Path parameters like `:id` are extracted and validated at runtime using functions like `require_int(request, "id")` which return `Result` types. The compiler does not verify that parameter names in your routes match those in your controllers—this is an intentional design decision favoring ergonomic APIs over compile-time guarantees. See [Discussion #15](https://github.com/TrustBound/dream/discussions/15) for exploration of type-safe alternatives.

**Performance:** The router uses a radix trie internally for O(path depth) lookup, making route matching extremely fast regardless of the number of routes. Benchmark results show ~1.3-1.5μs per lookup whether you have 100 or 1000 routes.

### 2. Server

Dream provides a Mist HTTP server adapter. Mist is the underlying BEAM web server.

`Dream(server, context, services, router)` is an opaque type. You build it with the functions in `dream/servers/mist/server`. The `router` parameter is `NoRouter` until you call `router()`, and then it is the `Router(context, services)` you gave. With no context or services, the type of an app with a router is `Dream(Builder(Connection, ResponseData), EmptyContext, EmptyServices, Router(EmptyContext, EmptyServices))`:

#### Server with no context or services <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_server.gleam#L43-L51"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_simple_server() -> Dream(
  Builder(Connection, ResponseData),
  EmptyContext,
  EmptyServices,
  Router(EmptyContext, EmptyServices),
) {
  server()
  |> router(create_router())
  |> bind("localhost")
```

**Builder pattern:** call `context()` and `services()` before `router()`, then `listen()`. The compiler enforces this order. A router's type includes the context and services types, so `context()` and `services()` accept only an app that has no router yet. `listen()` accepts only an app that has a router.

#### Server with context and services <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_server.gleam#L65-L75"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_custom_server() -> Dream(
  Builder(Connection, ResponseData),
  MyContext,
  Services,
  Router(MyContext, Services),
) {
  server()
  |> context(MyContext(request_id: "", user: None))
  |> services(initialize_services())
  |> router(create_router())
  |> bind("localhost")
```

The `dream/dream` module has functions that read the settings of a `Dream` value. A server adapter uses them to start the server: `get_server`, `get_router`, `get_context`, `get_services`, `get_max_body_size`, `get_bind_interface` and `get_tls`. `set_tls` sets the certificate and key files. In your application, use `server.tls()` in place of `set_tls`. Before the server starts, the Mist adapter calls `port_probe.is_in_use` from `dream/servers/mist/port_probe` to check if the port is free. Each function has an example in its doc comment on [HexDocs](https://hexdocs.pm/dream/3.0.0/dream/dream.html).

### 3. Middleware

Middleware intercepts requests before they reach controllers.

**Signature:**

#### Middleware signature <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_context.gleam#L28-L33"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn auth_middleware(
  request: Request,
  context: AuthContext,
  services: Services,
  next: fn(Request, AuthContext, Services) -> Response,
) -> Response {
```

`next` has the controller type: `fn(Request, context, services) -> Response`.

**Execution:**

Middleware chains in the order listed. Each middleware can:
- Call `next()` to continue the chain
- Return early to short-circuit

**Example:**

#### Auth middleware that updates the context <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_context.gleam#L28-L66"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn auth_middleware(
  request: Request,
  context: AuthContext,
  services: Services,
  next: fn(Request, AuthContext, Services) -> Response,
) -> Response {
  case find_user(request, services) {
    Ok(user) -> {
      let updated_context = AuthContext(..context, user: Some(user))
      next(request, updated_context, services)
    }
    Error(Nil) -> create_text_response(unauthorized, "Unauthorized")
  }
}

pub fn show_profile(
  _request: Request,
  context: AuthContext,
  _services: Services,
) -> Response {
  case context.user {
    Some(user) -> create_text_response(ok, "Hello, " <> user.name)
    None -> create_text_response(unauthorized, "Unauthorized")
  }
}

pub fn create_router() -> Router(AuthContext, Services) {
  router()
  |> route(method: Get, path: "/profile", controller: show_profile, middleware: [
    auth_middleware,
  ])
}

fn find_user(request: Request, services: Services) -> Result(User, Nil) {
  use token <- try(
    get_header(request.headers, "Authorization") |> to_result(Nil),
  )
  key_find(services.users_by_token, token)
}
```

**Scopes:**

`router.scope(path:, with:, routes:)` adds every route of a second router under a path prefix. When a request matches one of these routes, the `with` function runs first. It has the shape of a middleware, but its `next` can take a different context type, so the controllers of the scope can get a context with more data, for example a signed-in user. Then the middleware of the route run, and then its controller. Inside, `scope` copies the routes into the same radix trie, so a scoped route has the same lookup cost and the same `404` and `405` answers as other routes. [Route requests and add middleware](https://hexdocs.pm/dream/3.0.0/guides/routing.html) shows an example.

### 4. Context System

Context holds per-request data that middleware can modify.

Dream uses `EmptyContext` until you set a context. Dream also provides `AppContext(request_id: String)` in `dream/context`:

#### Use AppContext <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_server.gleam#L54-L62"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_app_context_server() -> Dream(
  Builder(Connection, ResponseData),
  AppContext,
  EmptyServices,
  Router(AppContext, EmptyServices),
) {
  server()
  |> context(AppContext(request_id: ""))
  |> router(create_router())
```

**Custom context:**

#### A custom context <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_context.gleam#L16-L22"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub type User {
  User(name: String)
}

pub type AuthContext {
  AuthContext(request_id: String, user: Option(User))
}
```

Middleware receives context, can update it, and pass it to `next()`. Controllers receive the final context.

### 5. Services

Services are application-level dependencies injected at startup.

**Pattern:**

#### Services built once <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_server.gleam#L25-L36"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub type Database {
  Database(users: List(User))
}

pub type Services {
  Services(database: Database)
}

pub fn initialize_services() -> Services {
  let database = Database(users: [User(name: "Ada")])
  Services(database: database)
}
```

Injected once in `main()`, used everywhere:

#### Inject services at startup <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_server.gleam#L65-L81"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_custom_server() -> Dream(
  Builder(Connection, ResponseData),
  MyContext,
  Services,
  Router(MyContext, Services),
) {
  server()
  |> context(MyContext(request_id: "", user: None))
  |> services(initialize_services())
  |> router(create_router())
  |> bind("localhost")
}

pub fn main() {
  let assert Ok(Nil) =
    create_custom_server()
    |> listen(3000)
```

#### Singleton / Global Services

Services that maintain global state across requests should use a single shared
instance per application. Common use cases:
- Rate limiters
- In-memory caches
- Connection pools
- Global counters/metrics

A practical pattern is to use `dream_ets` or a supervised process started at
application boot and referenced from `Services`. See `examples/rate_limiter`
for a complete rate limiting implementation using ETS tables and the Services
pattern.

Middleware enriches the context before it reaches the controller.

## Type Safety

Dream is heavily typed:

- **Request/Response** - Structured types, not maps
- **Router** - Generic over context and services types
- **Controllers** - Type-checked signatures
- **Path parameters** - Extracted as strings, you convert as needed

The compiler catches most errors before runtime.

## Builder Pattern Consistency

Every configurable component uses the builder pattern:

### Server, router and HTTP client builders <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_builders.gleam#L21-L47"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_server() -> Dream(
  Builder(Connection, ResponseData),
  EmptyContext,
  EmptyServices,
  Router(EmptyContext, EmptyServices),
) {
  server()
  |> router(create_router())
  |> bind("localhost")
}

// Router
pub fn create_router() -> Router(EmptyContext, EmptyServices) {
  router.router()
  |> route(method: Get, path: "/", controller: show_home, middleware: [])
  |> route(method: Get, path: "/about", controller: show_about, middleware: [])
}

// HTTP client
pub fn create_users_request() -> ClientRequest {
  new()
  |> method(http.Get)
  |> scheme(Https)
  |> host("api.example.com")
  |> path("/users")
  |> timeout(5000)
}
```

Same pattern. Predictable API. Easy to learn.

## What Dream Provides vs. What You Provide

**Dream provides:**
- Core types (Request, Response, Router)
- Server adapter (Mist)
- HTTP client
- Middleware infrastructure
- Utilities (validation, response helpers, encoders)

**You provide:**
- Controllers
- Models
- Router configuration
- Services initialization
- Business logic

Dream is a library of building blocks. You compose them.

## Model-View-Controller (MVC) Architecture

Dream encourages a clean separation of concerns using the Model-View-Controller pattern. This architecture keeps your code organized, testable, and maintainable as your application grows.

### The Three Layers

**Controllers** handle HTTP concerns:
- Parse and validate request parameters
- Call models to fetch or update data
- Call operations for complex business logic
- Call views to format responses
- Map domain errors to HTTP status codes
- Return `Response` objects

**Models** handle data access:
- Execute database queries (functions that Dream Model generates on `dream_postgres`)
- Convert database rows to domain types
- Return `Result(domain_type, Error)`, with `Error` from `dream/http/error`
- Know nothing about HTTP, views, or business logic

**Views** handle presentation:
- Format domain types as strings (HTML, JSON, CSV, etc.)
- Pure functions with no side effects
- Know nothing about HTTP or data access

### Request Flow

Here's how a typical request flows through the MVC layers:

```text illustration
1. Router matches request → finds controller
2. Controller extracts parameters (e.g., `require_int(request, "id")`)
3. Controller calls Model to fetch data
4. Model queries database, returns domain type or error
5. Controller calls View to format data
6. View returns formatted string (HTML, JSON, etc.)
7. Controller wraps string in Response and returns it
```

### Complete Example

Let's trace through a complete example showing all three layers working together:

All three layers share the type `Task(id: Int, title: String, completed: Bool)`. The model reads from a list so that the example runs anywhere. A real model runs a query that Dream Model generates through `dream_postgres`.

#### Model: find a task <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_task_model.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
//// Architecture reference: a model
////
//// Finds a task and returns a domain type or a Dream error. It reads from a
//// list so that the example runs anywhere; a real model runs a query.

import dream/http/error.{type Error, NotFound}
import gleam/list.{find}
import gleam/result.{replace_error}
import snippets/architecture_task.{type Task}

pub fn get_task(tasks: List(Task), task_id: Int) -> Result(Task, Error) {
  find(tasks, fn(task) { task.id == task_id })
  |> replace_error(NotFound("Task not found"))
}
```

#### View: format a task <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_task_view.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
//// Architecture reference: a view
////
//// Pure functions that format a task as JSON or as HTML.

import gleam/json.{bool, int, object, to_string}
import gleam/string.{replace}
import snippets/architecture_task.{type Task}

pub fn to_json(task: Task) -> String {
  object([
    #("id", int(task.id)),
    #("title", json.string(task.title)),
    #("completed", bool(task.completed)),
  ])
  |> to_string()
}

pub fn to_html(task: Task) -> String {
  "<li class=\"task\">" <> escape_html(task.title) <> "</li>"
}

fn escape_html(text: String) -> String {
  text
  |> replace("&", "&amp;")
  |> replace("<", "&lt;")
  |> replace(">", "&gt;")
  |> replace("\"", "&quot;")
}
```

#### Controller: show a task <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_tasks_controller.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
//// Architecture reference: a controller
////
//// Reads the path parameter, calls the model, and calls the view for the
//// format that the client asks for.

import dream/context.{type EmptyContext}
import dream/http/api.{
  type Request, type Response, create_html_response, create_json_response,
  create_text_response, ok, require_int,
}
import dream/http/error.{error_to_status_code, get_error_message}
import dream/http/header.{get_header}
import gleam/option.{Some}
import gleam/result.{try}
import snippets/architecture_task.{type Task}
import snippets/architecture_task_model.{get_task}
import snippets/architecture_task_view.{to_html, to_json}

pub type Services {
  Services(tasks: List(Task))
}

pub fn show_task(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  let task_result = {
    use task_id <- try(require_int(request, "id"))
    get_task(services.tasks, task_id)
  }

  case task_result {
    Ok(task) -> respond_with_task(request, task)
    Error(http_error) ->
      create_text_response(
        error_to_status_code(http_error),
        get_error_message(http_error),
      )
  }
}

fn respond_with_task(request: Request, task: Task) -> Response {
  case get_header(request.headers, "Accept") {
    Some("application/json") -> create_json_response(ok, to_json(task))
    _ -> create_html_response(ok, to_html(task))
  }
}
```

### Separation of Concerns

Each layer has a single, clear responsibility:

- **Controllers** know about HTTP (requests, responses, status codes) but not about SQL or HTML structure
- **Models** know about data (database queries, domain types) but not about HTTP or presentation
- **Views** know about presentation (formatting, templates) but not about HTTP or data access

This separation makes your code:
- **Testable**: Test models without HTTP, test views without databases
- **Reusable**: Use the same model from REST API, GraphQL, or background jobs
- **Maintainable**: Change HTML structure without touching database code
- **Type-safe**: The compiler ensures each layer gets the right types

### When to Use Operations

For simple CRUD operations, the Controller → Model → View flow is sufficient. But when business logic gets complex, use the **Operations** pattern:

**Use Controllers directly when:**
- Simple CRUD (create, read, update, delete)
- Single model operation
- Direct request → model → view flow

**Use Operations when:**
- Coordinating multiple models or services
- Complex business rules or validation
- Reusable logic across multiple endpoints
- Side effects (indexing, notifications, events)

For example, publishing a post might require:
1. Update database (Model)
2. Index in search engine (Service)
3. Send notifications (Service)
4. Broadcast event (Service)

This coordination belongs in an Operation, not a Controller. See [Move a workflow into an operation](../guides/database-api.md#step-13-move-a-workflow-into-an-operation) and [Move a workflow into an operation](../guides/database-api.md#step-13-move-a-workflow-into-an-operation) for details.

### Best Practices

**Controllers:**
- Keep them thin—coordinate, don't calculate
- Use `require_*` functions for parameter validation
- Use flat `use` chains instead of nested `case` statements
- Map errors to responses in one place, for example with `error.error_to_status_code` and `error.get_error_message` from `dream/http/error`

**Models:**
- Return domain types, not SQL row types
- Convert database errors to `Error` from `dream/http/error`
- Keep database logic isolated from business logic
- Use type-safe SQL with Dream Model

**Views:**
- Pure functions with no side effects
- Accept domain types, return strings
- Handle multiple formats (JSON, HTML, CSV) in the same view module
- Compose templates for reusable HTML components

For detailed patterns and examples, see:
- [Build a database-backed JSON API](../guides/database-api.md) - Detailed MVC patterns
- [Move a workflow into an operation](../guides/database-api.md#step-13-move-a-workflow-into-an-operation) - Complex business logic
- [Render HTML and other formats](../guides/templates.md) - Content negotiation

## Design Decisions

### Why No Global Middleware?

Middleware is explicit per route. This makes it obvious which middleware runs on which route. No hunting through files to find what's running.

### Why Separate Context and Services?

- **Context** - Mutable, per-request data (user, request ID)
- **Services** - Immutable, application-level (database, config)

Separating them makes the distinction clear.

### Why No Closures?

Closures hide dependencies. Explicit parameters make dependencies visible:

#### A closure versus a parameter <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_closures.gleam#L21-L35"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_handler(
  database: Database,
) -> fn(Request, EmptyContext, EmptyServices) -> Response {
  fn(_request, _context, _services) { count_users(database) }
}

// Good: the database comes in as a parameter
pub fn handle_request(
  _request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  let database = services.database
  count_users(database)
}
```

`create_handler` returns a controller that holds the database, but the controller's type does not show it. `handle_request` gets the database from `Services`, so its signature shows where the data comes from.

The same rule applies to WebSocket handlers: instead of capturing services in
closures, bundle them into a `Dependencies` type and pass that into
`start_websocket` so each handler receives what it needs explicitly.

See the [WebSockets guide](../guides/websockets.md) for concrete patterns.

### Why Builder Pattern?

Fluent, readable, and type-safe. Each step transforms the previous value. No global state. No side effects.

## Performance

Dream runs on the BEAM. Performance characteristics:

- **Concurrent connections** - Thousands per core (BEAM is excellent at this)
- **Memory usage** - 1-2GB is normal for production apps
- **Response time** - Microseconds for routing, milliseconds for full request
- **Connection pooling** - `dream_postgres` keeps a pool of connections

The BEAM is battle-tested. It scales.

## Modules Ecosystem

Core provides routing and HTTP primitives. Other packages, such as a database client or an HTTP client, work with Dream. Each one has its own repository, its own version and its own releases, separate from Dream. The [Ecosystem](../index.md#-ecosystem) section of the documentation index lists each package with its current version.

### Core Module: `dream`

The core `dream` package provides:
- Router with pattern matching and middleware
- HTTP types (Request, Response, Header, Cookie)
- Response builders such as `create_json_response` and `create_html_response`
- Status constants (ok, created, not_found, etc.)
- Parameter validation (require_int, require_string, etc.)
- JSON validation (validate_json)
- Server adapter (Mist)

### Data Modules

**`dream_postgres`** - The PostgreSQL client
- Queries with typed parameters and row readers
- Every failure is a `dream_errors.Error`, with a kind such as `NotFound`
- A supervised connection pool
- Runs the functions that Dream Model generates from SQL files

#### Connect and query with dream_postgres <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_postgres.gleam#L6-L45"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_errors.{type Error, NotFound}
import dream_postgres/codec.{int, text}
import dream_postgres/config.{
  type Config, TlsOff, database, default_config, host, set_pool_size, tls,
}
import dream_postgres/error.{type PostgresError}
import dream_postgres/pool.{type Connection, start_pool}
import dream_postgres/query.{named, one, parameter, query}
import dream_postgres/row.{single}

pub fn create_database_config() -> Config {
  default_config()
  |> host("localhost")
  |> database("app")
  |> set_pool_size(10)
  // A local database with no TLS. Leave TLS on for a server on a network.
  |> tls(TlsOff)
}

pub fn connect_database() -> Result(Connection, Error(PostgresError)) {
  create_database_config()
  |> start_pool
}

pub fn find_user_name(id: Int, connection: Connection) -> String {
  "SELECT name FROM users WHERE id = $1"
  |> query
  |> named("user.find_name")
  |> parameter(int, id)
  |> one(single(text), connection)
  |> describe_user_name
}

pub fn describe_user_name(result: Result(String, Error(cause))) -> String {
  case result {
    Ok(name) -> name
    Error(NotFound(..)) -> "No such user"
    Error(_other) -> "The database query failed"
  }
}
```

`client.from_url` also exists. It reads the same settings from a connection URL, and it also returns a `Result` that you can handle.

**`dream_opensearch`** - OpenSearch client
- Document indexing and search
- Query builders (match_all, term, match)
- HTTP wrapper for OpenSearch API

#### Index a document with dream_opensearch <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_opensearch.gleam#L5-L21"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_opensearch/client.{type Client, type OpenSearchError, new}
import dream_opensearch/document.{index}
import gleam/json.{object, string, to_string}

pub fn create_client() -> Result(Client, OpenSearchError) {
  new("http://localhost:9200")
}

pub fn index_log_entry(
  message: String,
  opensearch: Client,
) -> Result(String, OpenSearchError) {
  let document_json =
    object([#("message", string(message))])
    |> to_string()
  index(opensearch, "logs", "doc-id-123", document_json)
}
```

### Utility Modules

**`dream_http_client`** - HTTP client with three execution modes
- **Blocking** (`send`) - Complete response at once (JSON APIs)
- **Yielder streaming** (`stream_yielder`) - Sequential chunks (AI responses, file downloads)
- **Process-based streaming** (`start_stream`) - Non-blocking streams with callbacks
- HTTPS support, configurable timeouts, builder pattern
- Built on Erlang's battle-tested `httpc`

#### Build and send a request <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_builders.gleam#L40-L52"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_users_request() -> ClientRequest {
  new()
  |> method(http.Get)
  |> scheme(Https)
  |> host("api.example.com")
  |> path("/users")
  |> timeout(5000)
}

pub fn fetch_users() -> Result(HttpResponse, SendError) {
  create_users_request()
  |> send()
}
```

Each builder step returns a new request. `client.send()` sends it and returns `Result(HttpResponse, SendError)`. For streaming, see `stream_yielder` and `start_stream` in the module docs.

**`dream_config`** - Configuration management
- Environment variable loading
- .env file support
- Type-safe configuration loading

#### Load configuration with dream_config <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_config.gleam#L6-L20"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_config/loader.{
  describe, describe_load_error, get_int, get_required, load_dotenv,
}
import gleam/result.{map_error, try, unwrap}

pub type AppConfig {
  AppConfig(database_url: String, port: Int)
}

pub fn load_config() -> Result(AppConfig, String) {
  use _ <- try(load_dotenv() |> map_error(describe_load_error))
  use database_url <- try(get_required("DATABASE_URL") |> map_error(describe))
  let port = get_int("PORT") |> unwrap(3000)
  Ok(AppConfig(database_url: database_url, port: port))
}
```

**`dream_json`** - JSON encoding utilities
- JSON encoders for optional values and timestamps
- Convenience functions for common JSON encoding patterns

#### Encode optional fields with dream_json <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/architecture_json.gleam#L5-L19"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_json/json_encoders.{optional_int, optional_string}
import gleam/json.{object, to_string}
import gleam/option.{type Option}

pub type Profile {
  Profile(email: Option(String), age: Option(Int))
}

pub fn profile_to_json(profile: Profile) -> String {
  object([
    #("email", optional_string(profile.email)),
    #("age", optional_int(profile.age)),
  ])
  |> to_string()
}
```

**`dream_ets`** - ETS (Erlang Term Storage) utilities
- In-memory key-value storage
- Process-safe table operations
- Useful for caching, rate limiting, and shared state

### Using Modules

Modules are independent Gleam packages on Hex. Add the ones you need next to `dream`:

```toml
[dependencies]
dream = ">= 3.0.0 and < 4.0.0"
```

The `database` example adds `dream_postgres` next to `dream`. This is its `dream_postgres` line:

#### dream_postgres in the database example <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/database/gleam.toml#L9"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```toml
dream_postgres = { git = "https://github.com/TrustBound/dream_postgres.git", ref = "1ef5bf28a14b24e9a42a2734c16011d3c5dbcdf6" }
```

Each module has its own repository, with a README that has detailed usage examples: [dream_config](https://github.com/TrustBound/dream_config), [dream_ets](https://github.com/TrustBound/dream_ets), [dream_http_client](https://github.com/TrustBound/dream_http_client), [dream_json](https://github.com/TrustBound/dream_json), [dream_mock_server](https://github.com/TrustBound/dream_mock_server), [dream_opensearch](https://github.com/TrustBound/dream_opensearch) and [dream_postgres](https://github.com/TrustBound/dream_postgres).

### Module Philosophy

Dream modules follow the same principles as core:
- Explicit dependencies (no global state)
- Type-safe APIs
- Builder patterns for configuration
- Clear separation of concerns

Use only what you need. Mix and match modules as your application requires.

## Extending Dream

Want to add functionality?

- **Custom middleware** - Match the middleware signature
- **Custom context** - Define your own context type
- **Custom services** - Add fields to Services type
- **Custom response helpers** - Write functions that return Response

Dream doesn't lock you in. Extend as needed.

## API Stability

Dream is currently in pre-1.0 development. Nothing is considered stable yet, and the API may change between versions.

### Versioning Policy

- **0.x.x versions:** May have breaking changes. Use semantic versioning, but breaking changes are allowed in minor versions during pre-1.0 development.
- **1.0.0 and later:** Will follow semantic versioning strictly. Breaking changes only in major versions.

### What's Unlikely to Change

While nothing is guaranteed until 1.0.0, these core components are unlikely to change significantly:

- **Context system:** The pattern of per-request context passed to controllers
- **Services pattern:** Application-level dependencies injected via Services
- **Request/Response types:** Core HTTP request and response structures
- **Router:** Route matching and middleware chaining patterns

These form the foundation of Dream's architecture and changing them would require significant refactoring of existing applications.

### What May Change

Everything else is subject to change based on feedback and real-world usage:

- Function names and signatures
- Error types and handling
- Response builders
- Parameter validation APIs
- Module APIs
- Server configuration options

### Upgrading Between Versions

When upgrading between 0.x.x versions:
- Review the [CHANGELOG](../CHANGELOG.md) for breaking changes
- Test your application thoroughly
- Update code to match new APIs as needed

We aim to minimize breaking changes, but during pre-1.0 development, we prioritize getting the API right over maintaining backward compatibility.

## Further Reading

- [Design Principles](design-principles.md) - The "why" behind decisions
- [Build a database-backed JSON API](../guides/database-api.md) - Models, views, controllers in practice
- [Route requests and add middleware](../guides/routing.md) - Middleware in depth

---

**See Also:**
- [Design Principles](design-principles.md) - Why Dream is built this way
- [Dream vs Mist](dream-vs-mist.md) - What Dream adds over raw Mist

