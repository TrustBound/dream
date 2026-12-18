//// Post model - data operations only
////
//// This module handles database operations and returns domain types.
//// Presentation logic (JSON encoding) lives in views/post_view.

import dream/http/error.{type Error, InternalServerError, NotFound}
import dream_errors
import dream_postgres/error.{type PostgresError} as _
import dream_postgres/pool.{type Connection}
import gleam/dynamic/decode
import gleam/list
import gleam/option.{Some}
import gleam/result
import gleam/time/timestamp
import sql
import types/post.{type Post, Post}

/// List all posts for a user
pub fn list(db: Connection, user_id: Int) -> Result(List(Post), Error) {
  sql.list_posts(db, user_id)
  |> result.map(list.map(_, row_to_post))
  |> result.map_error(to_http_error)
}

/// Get a single post by ID
pub fn get(db: Connection, id: Int) -> Result(Post, Error) {
  sql.get_post(db, id)
  |> result.map(row_to_post)
  |> result.map_error(to_http_error)
}

/// Create a new post
pub fn create(
  db: Connection,
  user_id: Int,
  title: String,
  content: String,
) -> Result(Post, Error) {
  sql.create_post(db, user_id, title, Some(content))
  |> result.map(row_to_post)
  |> result.map_error(to_http_error)
}

/// Decoder for post create requests
pub fn decoder() -> decode.Decoder(#(String, String)) {
  use title <- decode.field("title", decode.string)
  use content <- decode.field("content", decode.string)
  decode.success(#(title, content))
}

// Private helpers - all named functions

fn row_to_post(row: sql.Post) -> Post {
  Post(
    id: row.id,
    user_id: row.user_id,
    title: row.title,
    content: row.content,
    created_at: option.unwrap(row.created_at, timestamp.system_time()),
  )
}

/// A query that finds no row is a 404. Every other failure is a 500.
fn to_http_error(error: dream_errors.Error(PostgresError)) -> Error {
  case error {
    dream_errors.NotFound(..) -> NotFound("Post not found")
    _ -> InternalServerError("Database error")
  }
}
