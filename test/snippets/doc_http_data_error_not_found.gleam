//// Example for the doc of `error.NotFound`.

import dream/http/error.{type Error, NotFound}
import gleam/int.{to_string}
import gleam/list.{key_find}
import gleam/result.{replace_error}

pub fn find_user(
  users: List(#(Int, String)),
  id: Int,
) -> Result(String, Error) {
  key_find(users, id)
  |> replace_error(NotFound("User not found"))
}

pub fn find_post(
  posts: List(#(Int, String)),
  id: Int,
) -> Result(String, Error) {
  key_find(posts, id)
  |> replace_error(NotFound(
    "Post with ID " <> to_string(id) <> " does not exist",
  ))
}
