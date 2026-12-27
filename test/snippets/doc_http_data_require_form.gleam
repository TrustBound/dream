//// Example for the docs of `params.require_form` and `params.require_field`.

import dream/http/error.{type Error}
import dream/http/params.{require_field, require_form}
import dream/http/request.{type Request}
import gleam/result.{try}

pub fn task_title(request: Request) -> Result(String, Error) {
  use form <- try(require_form(request))
  use title <- try(require_field(form, "title"))
  Ok(title)
}
