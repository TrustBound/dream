# Quickstart

Get a Dream web server running in a few minutes.

This quickstart is for people who are **new to Dream** and maybe also
new to Gleam. We will:

- Create a minimal project.
- Write two small files: one for the routes, one to start the server.
- Explain what each piece does in plain language.

You do **not** need to know Erlang/OTP or BEAM internals.

## Prerequisites

- [Gleam installed](https://gleam.run/getting-started/installing/)
- A few minutes of time

## Create Your Project

```bash
gleam new hello_dream
cd hello_dream
gleam add dream
```

## Write Your Server

Create `src/hello_dream/routes.gleam` for the routes:

### src/hello_dream/routes.gleam <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/hello_dream/routes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/context.{type EmptyContext}
import dream/http.{type Request, type Response, ok, text_response}
import dream/http/request.{Get}
import dream/router.{type EmptyServices, type Router, route, router}

fn index(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  text_response(ok, "Hello, World!")
}

pub fn create_app_router() -> Router(EmptyContext, EmptyServices) {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}
```

Then replace `src/hello_dream.gleam`, which starts the server:

### src/hello_dream.gleam <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/hello_dream.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/servers/mist/server.{bind, listen, router, server}
import hello_dream/routes.{create_app_router}

pub fn main() {
  server()
  |> router(create_app_router())
  |> bind("localhost")
  |> listen(3000)
}
```

## Run It

```bash
gleam run
```

Visit http://localhost:3000 - you should see "Hello, World!"

## How It Works

Let’s walk through the two files from top to bottom.

### Imports

#### The imports <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/hello_dream/routes.gleam#L3-L6"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/context.{type EmptyContext}
import dream/http.{type Request, type Response, ok, text_response}
import dream/http/request.{Get}
import dream/router.{type EmptyServices, type Router, route, router}
```

In words:

- `dream/context` gives you `EmptyContext`, the default context type.
- `dream/http` gives you the **Request** and **Response** types plus
  helpers like `text_response` and common status codes like `ok`.
- `dream/http/request.{Get}` brings in the HTTP method you will use in
  the router.
- `dream/router` gives you the `Router` and `EmptyServices` types and
  the `router()` and `route(...)` functions.

### The controller

#### The index controller <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/hello_dream/routes.gleam#L8-L14"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
fn index(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  text_response(ok, "Hello, World!")
}
```

This function is your **controller**. It:

- Receives a `Request`, a `Context`, and `Services`.
- Ignores them for now (the `_` prefix means “unused parameter”).
- Returns a `Response` created with `text_response(status, body)`.

You can imagine it as:

> "Whenever someone visits this route, send back 200 OK with the text
>  `Hello, World!`."

### The router

#### The app router <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/hello_dream/routes.gleam#L16-L19"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn create_app_router() -> Router(EmptyContext, EmptyServices) {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}
```

`create_app_router()` returns the router. `router()` creates an empty router.

`route(...)` adds one route:

- `method: Get` – only match HTTP GET requests.
- `path: "/"` – only match the root path.
- `controller: index` – call the `index` controller above.
- `middleware: []` – no middleware yet.

The `|>` operator is Gleam’s **pipe** operator. It takes the value on the
left and passes it as the **last argument** to the function on the
right. You can read it as “then”.

So:

#### An empty router, then a route <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/hello_dream/routes.gleam#L17-L18"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
```

means “start with an empty router, **then** add this route”.

### The server

#### Starting the server <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/hello_dream.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/servers/mist/server.{bind, listen, router, server}
import hello_dream/routes.{create_app_router}

pub fn main() {
  server()
  |> router(create_app_router())
  |> bind("localhost")
  |> listen(3000)
}
```

This file builds and starts the server:

- `dream/servers/mist/server` gives you the builder functions that run
  Dream on the Mist HTTP server.
- `hello_dream/router` gives you `create_app_router()` from the other file.
- `server()` – create a Dream server with default context and
  services.
- `|> router(create_app_router())` – attach the router.
- `|> bind("localhost")` – listen only on the local machine.
- `|> listen(3000)` – start listening on port 3000 and block forever.

The routes live in their own module, so this file uses only one function
named `router`: the server's.

Because Dream uses a **builder pattern**, each call returns a new value
with more configuration applied. There is no global state.

> Note: When using Dream’s default `EmptyContext`, you don’t need to call
> `context()` explicitly – it is set up automatically.

> Note: If you add `context()` or `services()`, call them
> before `router()`. `listen()` comes after `router()`.
> The compiler enforces this order: the router's type includes the context
> and services types. See [Builder order](concepts.md#builder-order).

### A note on performance

Dream uses a radix trie for routing, giving O(path depth) lookup
performance. This means 1000 routes perform nearly as fast as 10 routes
(~1.3μs per lookup regardless of route count). The router is fast enough
that it won’t be your bottleneck for typical apps.

## What's Next?

### Learn Core Concepts

- [Learning Path](learn/) - Structured set of short lessons
- [How It Works](concepts/how-it-works.md) - Request flow explained

### Build Something Specific

- [Authentication](guides/authentication.md) - Add JWT or session auth
- [Database](guides/controllers-and-models.md) - Connect to PostgreSQL
- [Streaming](guides/streaming.md) - Handle large files and real-time data
- [Multiple Formats](guides/multiple-formats.md) - Serve JSON, HTML, CSV

### Explore Examples

- [`examples/database`](../examples/database/) - Full CRUD API with PostgreSQL
- [`examples/streaming_capabilities`](../examples/streaming_capabilities/) - Advanced streaming
- [`examples/multi_format`](../examples/multi_format/) - JSON/HTML/CSV/HTMX
- [All Examples](../examples/) - Multiple working applications with extensive integration tests

**Want to understand this code?** Start with [Hello World](learn/01-hello-world.md) in the learning path.

