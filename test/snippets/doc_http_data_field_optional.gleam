//// Example for the doc of `params.get_optional_field`.

import dream/http/params
import gleam/option.{type Option}

pub fn task_description(form: List(#(String, String))) -> Option(String) {
  let description = params.get_optional_field(form, "description")
  description
}
