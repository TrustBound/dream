//// Naming conventions: Module Namespace
////
//// The module name gives the namespace, so a function name does not repeat
//// it. `user` is the module in `snippets/naming_user`.

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import snippets/naming_user.{type User, find, user_find}

pub fn show_user(id: Int) -> Result(User, Nil) {
  find(id)
}

pub fn app_router() {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

pub fn show_user_with_module_prefix(id: Int) -> Result(User, Nil) {
  user_find(id)
}

fn index(_request, _context, _services) {
  create_text_response(ok, "Home")
}
