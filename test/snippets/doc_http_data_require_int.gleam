//// Example for the doc of `params.require_int`.

import dream/http/error.{type Error}
import dream/http/params.{require_int}
import dream/http/request.{type Request}
import gleam/int.{to_string}
import gleam/result.{try}

pub fn user_path(request: Request) -> Result(String, Error) {
  // Using with gleam/result pipeline
  use id <- try(require_int(request, "id"))
  // ... rest of logic with id : Int
  Ok("/users/" <> to_string(id))
}
