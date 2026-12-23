//// Example for the doc of `params.get_optional_field`.

import dream/http/params.{get_optional_field}
import gleam/option.{type Option}

pub fn task_description(form: List(#(String, String))) -> Option(String) {
  let description = get_optional_field(form, "description")
  description
}
