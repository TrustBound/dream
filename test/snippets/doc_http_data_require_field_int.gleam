//// Example for the doc of `params.require_field_int`.

import dream/http/error.{type Error}
import dream/http/params.{require_field_int, require_form}
import dream/http/request.{type Request}
import gleam/result.{try}

pub fn task_priority(request: Request) -> Result(Int, Error) {
  use form <- try(require_form(request))
  use priority <- try(require_field_int(form, "priority"))
  Ok(priority)
}
