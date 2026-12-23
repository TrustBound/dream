//// Naming conventions: abbreviated variable names (bad)

import dream/http/api.{type Request, type Response, require_int}
import gleam/result.{try}
import snippets/naming_variables.{type Services, find_user, respond_with_user}

pub fn show_user(request: Request, _context, svcs: Services) -> Response {
  let response = {
    use uid <- try(require_int(request, "id"))
    find_user(svcs.users, uid)
  }
  respond_with_user(response)
}
