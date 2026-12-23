//// Lesson 2: the user view (src/views/user_view.gleam)

import gleam/json.{type Json, array, int, object, string, to_string}
import snippets/learn_building_api_user.{type User}

pub fn to_json(user: User) -> String {
  user_to_json_object(user)
  |> to_string()
}

pub fn list_to_json(users: List(User)) -> String {
  array(users, user_to_json_object)
  |> to_string()
}

fn user_to_json_object(user: User) -> Json {
  object([
    #("id", int(user.id)),
    #("name", string(user.name)),
    #("email", string(user.email)),
  ])
}
