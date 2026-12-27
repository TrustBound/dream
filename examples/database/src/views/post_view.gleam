//// Post view - presentation logic for posts
////
//// Pure formatting functions: Post → String
//// No Result types, no Response types, no error handling.

import dream_json/json_encoders.{optional_string, timestamp}
import gleam/json.{type Json, array, int, object, string, to_string}
import gleam/list.{map}
import gleam/option.{Some}
import types/post.{type Post}

/// Format single post as JSON string
///
/// ```gleam
/// import views/post_view.{record_to_json}
///
/// pub fn render_example(post) {
///   record_to_json(post)
/// }
/// ```
pub fn record_to_json(post: Post) -> String {
  to_json_object(post)
  |> to_string()
}

/// Format list of posts as JSON array string
///
/// ```gleam
/// import views/post_view.{list_to_json}
///
/// pub fn render_example(posts) {
///   list_to_json(posts)
/// }
/// ```
pub fn list_to_json(posts: List(Post)) -> String {
  map(posts, to_json_object)
  |> array(from: _, of: identity)
  |> to_string()
}

// Private helpers - all named functions

fn to_json_object(post: Post) -> Json {
  object([
    #("id", int(post.id)),
    #("user_id", int(post.user_id)),
    #("title", string(post.title)),
    #("content", optional_string(post.content)),
    #("created_at", timestamp(Some(post.created_at))),
  ])
}

fn identity(x: a) -> a {
  x
}
