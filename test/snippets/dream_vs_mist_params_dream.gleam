import dream/context.{type EmptyContext}
import dream/http/api.{
  type Request, type Response, create_json_response, create_text_response, ok,
  require_int,
}
import dream/http/error.{
  type Error, NotFound, error_to_status_code, get_error_message,
}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{listen, router, server, services}
import gleam/json.{int, object, string, to_string}
import gleam/list.{find}
import gleam/result.{replace_error, try}

pub type User {
  User(id: Int, name: String)
}

pub type Services {
  Services(users: List(User))
}

pub fn show_user(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  let user_result = {
    use id <- try(require_int(request, "id"))
    find_user(services.users, id)
  }

  case user_result {
    Ok(user) -> create_json_response(ok, user_to_json(user))
    Error(http_error) ->
      create_text_response(
        error_to_status_code(http_error),
        get_error_message(http_error),
      )
  }
}

pub fn initialize_services() -> Services {
  Services(users: [User(id: 1, name: "Ada")])
}

pub fn create_router() {
  router.router()
  |> route(
    method: Get,
    path: "/users/:id",
    controller: show_user,
    middleware: [],
  )
}

pub fn main() {
  let assert Ok(Nil) =
    server()
    |> services(initialize_services())
    |> router(create_router())
    |> listen(3000)
}

fn find_user(users: List(User), id: Int) -> Result(User, Error) {
  find(users, fn(user) { user.id == id })
  |> replace_error(NotFound("User not found"))
}

fn user_to_json(user: User) -> String {
  object([#("id", int(user.id)), #("name", string(user.name))])
  |> to_string()
}
