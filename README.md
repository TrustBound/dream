<div align="center">
  <img src="https://raw.githubusercontent.com/TrustBound/dream/main/ricky_and_lucy.png" alt="Ricky Moony and Lucy, a moon shaped mascot for Dream with the star shaped mascot for Gleam, each with cute cartoon eyes and a smile" width="200">

<b>Clean, composable web development for Gleam. No magic.</b>

</div>

<br />

<div align="center">
  <a href="https://hex.pm/packages/dream"><img src="https://img.shields.io/hexpm/v/dream" alt="Hex Package"></a>
  <a href="https://github.com/TrustBound/dream/releases"><img src="https://img.shields.io/github/v/release/TrustBound/dream?label=Release" alt="Latest Release"></a>
  <a href="https://hexdocs.pm/dream"><img src="https://img.shields.io/badge/hex-docs-lightgreen.svg" alt="HexDocs"></a>
  <a href="https://github.com/TrustBound/dream/blob/main/LICENSE.md"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
  <a href="https://gleam.run"><img src="https://img.shields.io/badge/gleam-%E2%9C%A8-ffaff3" alt="Gleam"></a>
</div>

<br />

## What is Dream?

Dream is a web toolkit for building production web servers in Gleam, with no hidden magic: everything your server does is in code you can read. It gives you helpers and suggests patterns, but it never makes you use them: take what helps, and bring your own for the rest. Out of the box, you can build fast, secure, dependable APIs, websites and services. It has thorough documentation and 100% test coverage. The Dream Team at [TrustBound](https://trustbound.ai/) stand behind it, because it's what we use for our own production systems. [Read through the guides](#guides) to see how Dream can help your projects.

## Features

### Routing

See every page and endpoint your app serves, in one place. [Read more](https://github.com/TrustBound/dream/blob/main/docs/guides/controllers-and-models.md).

| Feature | What you get |
|---|---|
| 🧭 **IDs from the URL** | A route like `/users/:id` gives you the ID, as a number or as text |
| ✳️ **Wildcards** | One route can serve a whole folder, or every image of a given type |
| 🧅 **Middleware** | Add checks such as sign-in or logging to any route, in the order you choose |
| 🔒 **Mistakes caught early** | A server that is set up wrong doesn't compile, so the mistake never ships |
| 🎯 **Plain functions** | Each handler is an ordinary function that you can test on its own |

### Reading requests

Read what a client sent, with a clear error when it is wrong. [Read more](https://github.com/TrustBound/dream/blob/main/docs/guides/rest-api.md).

| Feature | What you get |
|---|---|
| 📦 **Any upload** | Text and binary files both arrive whole, so nothing is lost |
| 🧾 **JSON in** | Turn a JSON body into your own type, or reply with what was wrong |
| 📝 **Forms, queries, cookies** | Read form fields, query strings or cookies by name |
| 📏 **Size limits** | Huge requests can't fill your memory: they stop at 10 MB, or your own limit |
| 🚦 **Errors become statuses** | Return `NotFound` and the client gets a 404, with no codes to remember |

### Sending responses

Send any common response in one line. [Read more](https://github.com/TrustBound/dream/blob/main/docs/guides/multiple-formats.md).

| Feature | What you get |
|---|---|
| 📄 **Every format** | Text, JSON, HTML, files or a redirect, each in one call |
| 🔢 **Readable statuses** | Write `not_found` in place of `404`, so your code says what it means |
| 📁 **Static files** | Serve a folder of files, with an optional file list and your own 404 page |

### Streaming and live updates

Big files and live updates, without running out of memory. [Read more](https://github.com/TrustBound/dream/blob/main/docs/guides/streaming.md).

| Feature | What you get |
|---|---|
| 🌊 **Large downloads** | Send a big file or report without loading all of it into memory |
| 📤 **Large uploads** | Handle a big upload piece by piece, as it arrives |
| 📡 **Server-sent events** | Push live updates to a browser, such as notifications or progress |
| 💬 **WebSockets** | Two-way live connections for chat, games or dashboards |
| 📣 **Broadcasts** | Send one message to every connected user at once |

### Serving in production

Go live over HTTPS, then stop cleanly when you deploy. [Read more](https://github.com/TrustBound/dream/blob/main/docs/guides/http2.md).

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

### src/hello/routes.gleam <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/hello/routes.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{route, router}

fn index(_request, _context, _services) {
  text_response(ok, "Hello, world!")
}

pub fn app_router() {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}
```

### src/hello.gleam <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/hello.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/servers/mist/server.{bind, listen, router, server}
import hello/routes.{app_router}

pub fn main() {
  server()
  |> router(app_router())
  |> bind("localhost")
  |> listen(3000)
}
```

**Run this:** `gleam run` → visit `http://localhost:3000/` → see `Hello, world!`

## Installation

```bash
gleam add dream
```

## Guides

- [Quickstart](https://github.com/TrustBound/dream/blob/main/docs/quickstart.md): a running server, with every type written out
- [Learn Dream](https://github.com/TrustBound/dream/blob/main/docs/learn/index.md): from hello world to an API with authentication, in four lessons
- [REST API](https://github.com/TrustBound/dream/blob/main/docs/guides/rest-api.md): pagination, validation and versioning for a production API
- [Controllers and Models](https://github.com/TrustBound/dream/blob/main/docs/guides/controllers-and-models.md): where each piece of an app goes
- [Multiple Formats](https://github.com/TrustBound/dream/blob/main/docs/guides/multiple-formats.md): JSON, HTML, CSV and HTMX from the same data
- [Streaming](https://github.com/TrustBound/dream/blob/main/docs/guides/streaming.md): uploads, server-sent events, large responses and streaming middleware
- [Server-Sent Events](https://github.com/TrustBound/dream/blob/main/docs/guides/sse.md): live updates from the server to the browser
- [WebSockets](https://github.com/TrustBound/dream/blob/main/docs/guides/websockets.md): two-way connections, with a chat room
- [HTTP/2](https://github.com/TrustBound/dream/blob/main/docs/guides/http2.md): HTTPS, plus HTTP/2 for browsers, proxies and other clients
- [Authentication](https://github.com/TrustBound/dream/blob/main/docs/guides/authentication.md): tokens, sessions and roles
- [File Uploads](https://github.com/TrustBound/dream/blob/main/docs/guides/file-uploads.md): multipart forms and how to check them
- [Operations](https://github.com/TrustBound/dream/blob/main/docs/guides/operations.md): business logic that spans several models
- [Templates](https://github.com/TrustBound/dream/blob/main/docs/guides/templates.md): server-side pages with Matcha
- [Testing](https://github.com/TrustBound/dream/blob/main/docs/guides/testing.md): unit and integration tests for your app
- [Deployment](https://github.com/TrustBound/dream/blob/main/docs/guides/deployment.md): running Dream in production
- [Examples](https://github.com/TrustBound/dream/tree/main/examples): complete apps you can run
- [API reference](https://hexdocs.pm/dream): every public function and type

## Requirements

- Gleam 1.19.2 and Erlang/OTP 28. CI builds and tests Dream with these versions.
- Dream runs on Erlang. It doesn't support the JavaScript target yet.
- Dream comes with a server adapter for [Dream HTTP Server](https://hex.pm/packages/dream_http_server), which runs on [Dream Socket Server](https://hex.pm/packages/dream_socket_server). You can write an adapter for any other server. These two packages keep the module names `mist` and `glisten`, so don't add the `mist` or `glisten` packages to a project that uses this adapter. [More about the server packages](https://github.com/TrustBound/dream/blob/main/docs/contributing/http-server-packages.md).

## About Dream

[Dream](https://github.com/TrustBound/dream) is a collection of Gleam packages for building production web applications. Each package implements its standards completely, shares the same naming and style as the others, and is fully tested. TrustBound builds Dream for its own production systems and shares it in the hope that it helps yours.

This package is the web server. The other packages, such as Dream Postgres, Dream HTTP Client and Dream Test, work with it or on their own.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE.md)

Dream HTTP Server is built on [mist](https://github.com/rawhat/mist), and Dream Socket Server on [glisten](https://github.com/rawhat/glisten). Both are by Alex Manning and contributors (Apache-2.0).
