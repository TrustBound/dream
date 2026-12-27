//// The lookup of a path parameter, shared by `dream/http/request` and
//// `dream/http/transaction`, so a missing parameter gives one message.

import dream/http/error.{type Error, BadRequest}
import gleam/list.{key_find}
import gleam/result.{replace_error}

/// The raw value of the path parameter `name`, or the message
/// `Missing required path parameter: <name>` when the route has no such
/// parameter.
pub fn find(
  params: List(#(String, String)),
  name: String,
) -> Result(String, Error) {
  key_find(params, name)
  |> replace_error(BadRequest("Missing required path parameter: " <> name))
}
