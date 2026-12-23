//// Post operations - Business logic for post management
////
//// This module contains pure domain logic for post operations.
//// It returns Result types with dream.Error.

import dream/http/error.{type Error}
import dream_postgres/pool.{type Connection}
import models/post.{create, get, list} as _
import types/post.{type Post}

/// Get a post by ID
///
/// ```gleam
/// import operations/post_operations.{get_post}
///
/// pub fn load_example(database) {
///   get_post(7, database)
/// }
/// ```
pub fn get_post(id: Int, database: Connection) -> Result(Post, Error) {
  get(id, database)
}

/// List posts for a user
///
/// ```gleam
/// import operations/post_operations.{find_posts}
///
/// pub fn load_example(database) {
///   find_posts(1, database)
/// }
/// ```
pub fn find_posts(
  user_id: Int,
  database: Connection,
) -> Result(List(Post), Error) {
  list(user_id, database)
}

/// Create a new post
///
/// ```gleam
/// import operations/post_operations.{create_post}
///
/// pub fn preview(database) {
///   create_post(1, "Write the guide", "Read the plan", database)
/// }
/// ```
pub fn create_post(
  user_id: Int,
  title: String,
  content: String,
  database: Connection,
) -> Result(Post, Error) {
  create(user_id, title, content, database)
}
