//// Post model - data operations only
////
//// This module handles database operations and returns domain types.
//// Presentation logic (JSON encoding) lives in views/post_view.

import dream/http/error.{type Error, InternalServerError, NotFound}
import dream_errors
import dream_postgres/error.{type PostgresError} as _
import dream_postgres/pool.{type Connection}
import gleam/dynamic/decode.{type Decoder, field, string, success}
import gleam/list
import gleam/option.{Some, unwrap}
import gleam/result.{map, map_error}
import gleam/time/timestamp.{system_time}
import sql.{create_post, find_posts, get_post}
import types/post.{type Post, Post}

/// List all posts for a user
///
/// ```gleam
/// import models/post.{list}
///
/// pub fn load_example(database) {
///   list(1, database)
/// }
/// ```
pub fn list(user_id: Int, database: Connection) -> Result(List(Post), Error) {
  find_posts(user_id, database)
  |> map(list.map(_, row_to_post))
  |> map_error(error_to_http_error)
}

/// Get a single post by ID
///
/// ```gleam
/// import models/post.{get}
///
/// pub fn load_example(database) {
///   get(7, database)
/// }
/// ```
pub fn get(id: Int, database: Connection) -> Result(Post, Error) {
  get_post(id, database)
  |> map(row_to_post)
  |> map_error(error_to_http_error)
}

/// Create a new post
///
/// ```gleam
/// import models/post.{create}
///
/// pub fn preview(database) {
///   create(1, "Write the guide", "Read the plan", database)
/// }
/// ```
pub fn create(
  user_id: Int,
  title: String,
  content: String,
  database: Connection,
) -> Result(Post, Error) {
  create_post(user_id, title, Some(content), database)
  |> map(row_to_post)
  |> map_error(error_to_http_error)
}

/// Decoder for post create requests
///
/// ```gleam
/// import models/post.{decoder}
///
/// pub fn preview() {
///   decoder()
/// }
/// ```
pub fn decoder() -> Decoder(#(String, String)) {
  use title <- field("title", string)
  use content <- field("content", string)
  success(#(title, content))
}

// Private helpers - all named functions

fn row_to_post(row: sql.Post) -> Post {
  Post(
    id: row.id,
    user_id: row.user_id,
    title: row.title,
    content: row.content,
    created_at: unwrap(row.created_at, system_time()),
  )
}

/// A query that finds no row is a 404. Every other failure is a 500.
fn error_to_http_error(error: dream_errors.Error(PostgresError)) -> Error {
  case error {
    dream_errors.NotFound(..) -> NotFound("Post not found")
    _ -> InternalServerError("Database error")
  }
}
