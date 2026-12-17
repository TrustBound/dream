# How to plan a change to Dream

Use this file when you write a plan for a change to Dream, or to an app that uses Dream. It says where code goes and what a plan must answer.

It does not repeat the rules for code. Read these first, because a plan that breaks one of them is not ready:

- `.cursor/commands/standards.md`: names, errors, control flow, tests
- `docs/reference/api-design.md`: the shape of a public function
- `docs/reference/public-api.md`: what a package makes public
- `docs/contributing/testing.md`: how to test

The written standard decides. Some older code does not follow it yet. Do not copy that code, and do not use it as a reason to question a rule.

---

## 1. Principles

- **Dream is a library, not a framework.** Give users pieces that they put together.
- **Explicit, with no magic.** A reader can see everything that happens.
- **Dependencies are parameters.** There is no global state.
- **Simple over clever.** Solve the problem that you have.
- **Fix the cause.** If the correct fix is not possible, stop and ask. Do not plan a workaround.

---

## 2. Where code goes in an app

Dream does not force a structure. This is the one that we use.

| Folder | Job | It does not |
| --- | --- | --- |
| `controllers/` | HTTP: read the request, choose the response | hold SQL or business rules |
| `models/` | Read and write data, give domain types | know about HTTP |
| `operations/` | Business rules that use more than one model | make JSON or HTML |
| `views/` | Turn domain types into JSON, HTML or CSV | load data |
| `middleware/` | Work before or after a controller | hide itself. Each route lists its own |
| `services/` | Start shared things one time | change for each request |

- **Services** holds what the whole app shares, such as the database and HTTP clients.
- **Context** holds data for one request, such as the user and the request id.
- Only a controller or middleware receives `Services`. It passes the specific value on.

---

## 3. The patterns

### Model

A model takes the connection as its last argument. It returns domain types and typed errors, never a response.

```gleam
import models/user_queries.{type Connection, select_user}

pub type User {
  User(id: Int, name: String)
}

pub type UserError {
  /// No user has this id.
  UserMissing(id: Int)
  /// The database did not answer. `reason` is for the log only.
  UserStoreDown(reason: String)
}

pub fn load_user(id: Int, database: Connection) -> Result(User, UserError) {
  case select_user(id, database) {
    Ok([#(id, name), ..]) -> Ok(User(id:, name:))
    Ok([]) -> Error(UserMissing(id:))
    Error(reason) -> Error(UserStoreDown(reason:))
  }
}
```

### View

A view is a pure function from a domain type to text.

```gleam
import gleam/json.{int, object, string, to_string}
import models/user.{type User}

pub fn format_user_json(user: User) -> String {
  object([
    #("id", int(user.id)),
    #("name", string(user.name)),
  ])
  |> to_string
}
```

### Controller

A controller reads the request, calls a model or an operation, and chooses the response. It handles every error, with one `case` in each function.

```gleam
import context.{type Context}
import dream/http/error.{message}
import dream/http/params.{require_int}
import dream/http/request.{type Request}
import dream/http/response.{type Response, json_response, text_response}
import dream/http/status.{bad_request, internal_server_error, not_found, ok}
import gleam/io.{println_error}
import models/user.{type UserError, UserMissing, UserStoreDown, load_user}
import models/user_queries.{type Connection}
import services.{type Services}
import views/user_view.{format_user_json}

pub fn show_user(
  request: Request,
  _context: Context,
  services: Services,
) -> Response {
  case require_int(request, "id") {
    Ok(id) -> show_user_by_id(id, services.database)
    Error(reason) -> text_response(bad_request, message(reason))
  }
}

fn show_user_by_id(id: Int, database: Connection) -> Response {
  case load_user(id, database) {
    Ok(user) -> json_response(ok, format_user_json(user))
    Error(reason) -> handle_user_error(reason)
  }
}

fn handle_user_error(error: UserError) -> Response {
  case error {
    UserMissing(_id) -> text_response(not_found, "User not found")
    UserStoreDown(reason:) -> {
      println_error("the user store is down: " <> reason)
      text_response(internal_server_error, "Something went wrong")
    }
  }
}
```

The response never shows an internal reason. The reason goes to the log.

### Operation

Use an operation when a business rule needs more than one model or service. Use a controller with a model when it does not.

```gleam
import gleam/result.{try}
import models/post.{type Post, type PostError, Post, load_post, save_post}
import models/user_queries.{type Connection}
import services/search.{type SearchClient, index_post}

pub fn publish_post(
  id: Int,
  database: Connection,
  search: SearchClient,
) -> Result(Post, PostError) {
  use post <- try(load_post(id, database))
  use published <- try(save_post(Post(..post, published: True), database))
  use Nil <- try(index_post(published, search))
  Ok(published)
}
```

### Middleware

Middleware is for work that many routes share, such as logging or sign-in. It holds no business rules. `next` is the one function that Dream passes in.

```gleam
import context.{type Context, Context}
import dream/http/header.{get_header}
import dream/http/request.{type Request}
import dream/http/response.{type Response, text_response}
import dream/http/status.{unauthorized}
import gleam/option.{None, Some}
import services.{type Services}
import services/sign_in.{authenticate_token}

pub fn require_user(
  request: Request,
  context: Context,
  services: Services,
  next: fn(Request, Context, Services) -> Response,
) -> Response {
  case get_header(request.headers, "Authorization") {
    Some(token) -> continue_as_user(request, context, services, next, token)
    None -> text_response(unauthorized, "Sign in first")
  }
}

fn continue_as_user(
  request: Request,
  context: Context,
  services: Services,
  next: fn(Request, Context, Services) -> Response,
  token: String,
) -> Response {
  case authenticate_token(token, services.database) {
    Some(user) -> next(request, Context(..context, user: Some(user)), services)
    None -> text_response(unauthorized, "Sign in again")
  }
}
```

---

## 4. Where code goes in Dream

- **Core** (`src/dream/`): only what every app needs, such as requests, responses, the router and the server. A status is a plain `Int`, with constants in `dream/http/status`.
- **Other packages**: each one has its own repository, such as Dream Postgres and Dream HTTP Client. A package works without Dream, and depends only on packages in a lower layer.
- **Hidden code**: goes under `src/<package>/internal/`, in the folder of its job.
- **Validation and responses stay apart.** Validation returns a `Result`. A controller turns that into a response.

---

## 5. What a plan answers

1. **What problem does this solve, and for whom?** Give a real example.
2. **What does a user write?** Show the call, with its imports, before you plan the inside.
3. **Which existing function or package does part of this already?** Use it.
4. **Which layer or module does each new function go in?** Give its full name and signature.
5. **What can go wrong?** Give each error its own constructor.
6. **Which behaviors need a test?** List them as test names. A name states the behavior, not how it is tested.
7. **Which docs change?** Name the pages, the doc comments, the changelog entry.
8. **What breaks for users?** If something does, say how they upgrade.

Before you show the plan, check each name and signature in it against `.cursor/commands/standards.md`.
