<div align="center">
  <img src="https://raw.githubusercontent.com/TrustBound/dream/main/ricky_and_lucy.png" alt="Ricky Moony and Lucy, a moon shaped mascot for Dream with the star shaped mascot for Gleam, each with cute cartoon eyes and a smile" width="200">

<b>Clean, composable web development for Gleam. No magic.</b>

</div>

<br />

<div align="center">
  <a href="https://hex.pm/packages/dream"><img src="https://img.shields.io/hexpm/v/dream" alt="Hex Package"></a>
  <a href="https://github.com/TrustBound/dream/releases"><img src="https://img.shields.io/github/v/release/TrustBound/dream?label=Release" alt="Latest Release"></a>
  <a href="https://hexdocs.pm/dream"><img src="https://img.shields.io/badge/hex-docs-lightgreen.svg" alt="HexDocs"></a>
  <a href="https://github.com/TrustBound/dream/blob/3.0.0/LICENSE.md"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
  <a href="https://gleam.run"><img src="https://img.shields.io/badge/gleam-%E2%9C%A8-ffaff3" alt="Gleam"></a>
</div>

<br />

## What is Dream?

Dream is a web toolkit for building production web servers in Gleam, with no hidden magic: everything your server does is in code you can read. It gives you helpers and suggests patterns, but it never makes you use them: take what helps, and bring your own for the rest. Out of the box, you can build fast, secure, dependable APIs, websites and services. It has thorough documentation and 100% test coverage. The Dream Team at [TrustBound](https://trustbound.ai/) stand behind it, because it's what we use for our own production systems. [Read through the guides](#guides) to see how Dream can help your projects.

## Features

### Routing

See every page and endpoint your app serves, in one place. [Read more](https://hexdocs.pm/dream/3.0.0/guides/routing.html).

| Feature | What you get |
|---|---|
| 🧭 **IDs from the URL** | A route like `/users/:id` gives you the ID, as a number or as text |
| ✳️ **Wildcards** | One route can serve a whole folder, or every image of a given type |
| 🧅 **Middleware** | Add checks such as sign-in or logging to any route, in the order you choose |
| 🔒 **Mistakes caught early** | A server that is set up wrong doesn't compile, so the mistake never ships |
| 🎯 **Plain functions** | Each handler is an ordinary function that you can test on its own |

### Reading requests

Read what a client sent, with a clear error when it is wrong. [Read more](https://hexdocs.pm/dream/3.0.0/guides/request-data.html).

| Feature | What you get |
|---|---|
| 📦 **Any upload** | Text and binary files both arrive whole, so nothing is lost |
| 🧾 **JSON in** | Turn a JSON body into your own type, or reply with what was wrong |
| 📝 **Forms, queries, cookies** | Read form fields, query strings or cookies by name |
| 📏 **Size limits** | Huge requests can't fill your memory: they stop at 10 MB, or your own limit |
| 🚦 **Errors become statuses** | Return `NotFound` and the client gets a 404, with no codes to remember |

### Sending responses

Send any common response in one line. [Read more](https://hexdocs.pm/dream/3.0.0/guides/responses.html).

| Feature | What you get |
|---|---|
| 📄 **Every format** | Text, JSON, HTML, files or a redirect, each in one call |
| 🔢 **Readable statuses** | Write `not_found` in place of `404`, so your code says what it means |
| 📁 **Static files** | Serve a folder of files, with an optional file list and your own 404 page |

### Streaming and live updates

Big files and live updates, without running out of memory. [Read more](https://hexdocs.pm/dream/3.0.0/guides/streaming.html).

| Feature | What you get |
|---|---|
| 🌊 **Large downloads** | Send a big file or report without loading all of it into memory |
| 📤 **Large uploads** | Handle a big upload piece by piece, as it arrives |
| 📡 **Server-sent events** | Push live updates to a browser, such as notifications or progress |
| 💬 **WebSockets** | Two-way live connections for chat, games or dashboards |
| 📣 **Broadcasts** | Send one message to every connected user at once |

### Serving in production

Go live over HTTPS, then stop cleanly when you deploy. [Read more](https://hexdocs.pm/dream/3.0.0/guides/http2.html).

| Feature | What you get |
|---|---|
| 🔐 **HTTPS** | Turn it on with your certificate files. A missing file is an error at startup. |
| ⚡ **HTTP/2** | Browsers use HTTP/2 as soon as HTTPS is on, and proxies can use it too |
| 🛑 **Clean stop** | Stop the server from anywhere in your app, and know it's down when the call returns |

### The Dream ecosystem

Packages with the same naming, style and testing as Dream. Each one works with Dream or on its own. [Read more](https://github.com/TrustBound?q=dream&type=public).

| Feature                                                                    | What you get                                                                     |
| -------------------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| 🐘 **[Dream Postgres](https://github.com/TrustBound/dream_postgres)**       | PostgreSQL utilities for Gleam with type-safe query helpers                      |
| 🧬 **[Dream Model](https://github.com/TrustBound/dream_model)**             | Your SQL, as typed Gleam functions.                                              |
| 🗄️ **[Dream Migrate](https://github.com/TrustBound/dream_migrate)**        | Database migrations you can trust in production.                                 |
| 🌐 **[Dream HTTP Client](https://github.com/TrustBound/dream_http_client)** | Type-safe HTTP client for Gleam with streaming support                           |
| 🔎 **[Dream OpenSearch](https://github.com/TrustBound/dream_opensearch)**   | Simple OpenSearch client for Gleam                                               |
| 📋 **[Dream JSON](https://github.com/TrustBound/dream_json)**               | Optional values and timestamps to JSON for Gleam. Missing means null.            |
| ⚙️ **[Dream Config](https://github.com/TrustBound/dream_config)**          | Typed settings for Gleam. Errors that name the variable.                         |
| 🗃️ **[Dream ETS](https://github.com/TrustBound/dream_ets)**                | Type-safe ETS tables for Gleam. Every call returns a Result.                     |
| 🚨 **[Dream Errors](https://github.com/TrustBound/dream_errors)**           | One error type for every Dream package                                           |
| 🆔 **[Dream UUID](https://github.com/TrustBound/dream_uuid)**               | Comprehensive UUID library for Gleam                                             |
| 🧪 **[Dream Test](https://github.com/TrustBound/dream_test)**               | Testing for Gleam, with coverage and recorded tests built in.                    |
| 🎭 **[Dream Mock Server](https://github.com/TrustBound/dream_mock_server)** | A mock HTTP server for testing your client. Real failures, on demand.            |
| 📎 **[Dream Snippets](https://github.com/TrustBound/dream_snippets)**       | Every code block in your docs, proven by a test                                  |
| 📐 **[Dream Rangefinder](https://github.com/TrustBound/dream_rangefinder)** | Find the lowest and highest compatible range for your Gleam project dependencies |

## A Quick Example

### Hello, world <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/readme_hello_server.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream/blob/3.0.0/docs/guides/getting-started.md#hello-world-"><img align="right" alt="Guide: Build your first Dream server" title="Guide: Build your first Dream server" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

```gleam
//// README: A Quick Example
////
//// The smallest useful Dream server, as shown in the root README.

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{bind, listen, router, server}

pub fn app_router() {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

pub fn main() {
  let assert Ok(Nil) =
    server()
    |> router(app_router())
    |> bind("localhost")
    |> listen(3000)
}

fn index(_request, _context, _services) {
  create_text_response(ok, "Hello, world!")
}
```

**Run this:** `gleam run` → visit `http://localhost:3000/` → see `Hello, world!`

## Installation

Run `gleam add dream` in your Gleam project to install the latest published release from Hex. These examples target Dream 3. If Hex still lists Dream 2, use the [documentation for the published release](https://hexdocs.pm/dream/) or run the examples in the `release/3.0.0` checkout. See the [upgrade guide](docs/guides/upgrading-to-3.md) before changing a Dream 2 application.

## Guides

Upgrading from Dream 2? [Upgrade from Dream 2 to 3](https://hexdocs.pm/dream/3.0.0/guides/upgrading-to-3.html) gives every change, with the Dream 2 code next to the Dream 3 code.

- [Build your first Dream server](https://hexdocs.pm/dream/3.0.0/guides/getting-started.html) - From an empty folder to a tested route.
- [The BEAM for Dream developers](https://hexdocs.pm/dream/3.0.0/guides/beam.html) - How the runtime runs your app, and the common traps, each with its fix.
- [Route requests and add middleware](https://hexdocs.pm/dream/3.0.0/guides/routing.html) - Path parameters, custom methods, context and middleware.
- [Read request data safely](https://hexdocs.pm/dream/3.0.0/guides/request-data.html) - Query strings, JSON that reports every error, and forms.
- [Send responses, cookies and files](https://hexdocs.pm/dream/3.0.0/guides/responses.html) - Redirects, downloads, cookies and static files.
- [Build a database-backed JSON API](https://hexdocs.pm/dream/3.0.0/guides/database-api.html) - PostgreSQL with Dream Model, Dream Migrate and operations.
- [Grow a JSON API](https://hexdocs.pm/dream/3.0.0/guides/api-patterns.html) - Pagination, errors, versioning, filtering and CORS.
- [Load configuration and fail early](https://hexdocs.pm/dream/3.0.0/guides/configuration.html) - Typed settings read one time at startup with `dream_config`, a clear error, and secrets kept out of logs.
- [Call another API from a controller](https://hexdocs.pm/dream/3.0.0/guides/calling-other-apis.html) - `dream_http_client` in an app: timeouts, typed errors, 502 and 504 answers, JSON and a streamed reply.
- [Add a cache and a rate limit](https://hexdocs.pm/dream/3.0.0/guides/caching-and-rate-limiting.html) - Shared state in ETS with `dream_ets`: a cache with expiry, and a per-client limit that answers 429.
- [Run background work](https://hexdocs.pm/dream/3.0.0/guides/background-work.html) - Answer 202 at once, and run the job in a supervised worker with a bounded queue, timeouts and a clean stop.
- [Add search to a Dream app](https://hexdocs.pm/dream/3.0.0/guides/search.html) - An OpenSearch index beside the system of record, and the answers when search is down.
- [Render HTML and other formats](https://hexdocs.pm/dream/3.0.0/guides/templates.html) - Matcha templates, and one route in many formats.
- [Stream responses and uploads](https://hexdocs.pm/dream/3.0.0/guides/streaming.html) - Streamed downloads and uploads, and a broken upload.
- [Push live updates with server-sent events](https://hexdocs.pm/dream/3.0.0/guides/sse.html) - Typed SSE actors and a broadcaster.
- [Build a chat with WebSockets](https://hexdocs.pm/dream/3.0.0/guides/websockets.html) - Typed WebSocket actors and a chat room.
- [Serve HTTPS and HTTP/2](https://hexdocs.pm/dream/3.0.0/guides/http2.html) - TLS, ALPN and prior knowledge.
- [Test your controllers and your app](https://hexdocs.pm/dream/3.0.0/guides/testing.html) - Dream Test for controllers, middleware, routes and servers.
- [Test a Dream app that calls other APIs](https://hexdocs.pm/dream/3.0.0/guides/testing-with-recorded-http.html) - Recorded HTTP calls, with the base request in services.
- [Test a Dream app's database code with recorded queries](https://hexdocs.pm/dream/3.0.0/guides/testing-with-recorded-queries.html) - Recorded PostgreSQL queries, with the connection in services.
- [Test a Dream app against a fake API](https://hexdocs.pm/dream/3.0.0/guides/testing-with-a-fake-api.html) - A fake service from `dream_mock_server`: error statuses, timeouts, streams and a contract test.
- [Deploy with Docker](https://hexdocs.pm/dream/3.0.0/guides/deployment.html) - The image, Compose, migrations and health checks.
- [Start, stop and troubleshoot the server](https://hexdocs.pm/dream/3.0.0/guides/operating.html) - Start errors, body limits and stopping.

## Requirements

- Gleam 1.19.2 and Erlang/OTP 28. CI builds and tests Dream with these versions.
- Dream runs on Erlang. It doesn't support the JavaScript target yet.
- Dream comes with a server adapter for [Dream HTTP Server](https://hex.pm/packages/dream_http_server), which runs on [Dream Socket Server](https://hex.pm/packages/dream_socket_server). You can write an adapter for any other server. These two packages keep the module names `mist` and `glisten`, so don't add the `mist` or `glisten` packages to a project that uses this adapter. [More about the server packages](https://github.com/TrustBound/dream/blob/3.0.0/docs/contributing/http-server-packages.md).

## About Dream

[Dream](https://github.com/TrustBound/dream) is a collection of Gleam packages for building production web applications. Each package implements its standards completely, shares the same naming and style as the others, and is fully tested. TrustBound builds Dream for its own production systems and shares it in the hope that it helps yours.

This package is the web server. The other packages, such as Dream Postgres, Dream HTTP Client and Dream Test, work with it or on their own.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE.md)

Dream HTTP Server is built on [mist](https://github.com/rawhat/mist), and Dream Socket Server on [glisten](https://github.com/rawhat/glisten). Both are by Alex Manning and contributors (Apache-2.0).
