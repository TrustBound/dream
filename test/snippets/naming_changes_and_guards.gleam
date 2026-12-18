//// Naming: `apply_{noun}` changes a value by a second value that describes
//// the changes, and `require_{noun}` goes on with the next step only when a
//// condition holds.

import dream/http.{
  type Request, type Response, get_cookie_value_by_name, ok, text_response,
  unauthorized,
}
import gleam/dict.{type Dict}
import gleam/list.{filter}
import gleam/option.{type Option, None, Some}

pub type Schema {
  Schema(tables: List(String))
}

pub type Migration {
  AddTable(name: String)
  RemoveTable(name: String)
}

pub type User {
  User(id: Int, name: String)
}

pub type Context {
  Context(sessions: Dict(String, User))
}

pub fn apply_migration(schema: Schema, migration: Migration) -> Schema {
  case migration {
    AddTable(name:) -> Schema(tables: [name, ..schema.tables])
    RemoveTable(name:) ->
      Schema(tables: filter(schema.tables, is_other(_, name)))
  }
}

pub fn require_user(
  request: Request,
  context: Context,
  next: fn(User) -> Response,
) -> Response {
  case get_session_user(request, context) {
    Some(user) -> next(user)
    None -> text_response(unauthorized, "Sign in first")
  }
}

pub fn handle_profile(
  request: Request,
  context: Context,
  _services,
) -> Response {
  use user <- require_user(request, context)
  text_response(ok, "Hello, " <> user.name)
}

fn is_other(table: String, name: String) -> Bool {
  table != name
}

fn get_session_user(request: Request, context: Context) -> Option(User) {
  get_cookie_value_by_name(request.cookies, "session")
  |> option.then(get_user_by_session(context, _))
}

fn get_user_by_session(context: Context, session: String) -> Option(User) {
  dict.get(context.sessions, session)
  |> option.from_result
}
