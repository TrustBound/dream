//// Shopping lists in PostgreSQL. Each function takes the connection as
//// its first parameter, so a test can give it a recorded connection.

import dream_errors.{type Error}
import dream_postgres/codec.{int, text}
import dream_postgres/error.{type PostgresError, get_constraint_name}
import dream_postgres/pool.{type Connection}
import dream_postgres/query.{
  affected, load_optional_row, named, one, parameter, query,
}
import dream_postgres/row.{column, row, single}
import dream_postgres/transaction.{
  create_rollback_failure, run_transaction, transaction,
}
import gleam/function.{identity}
import gleam/list.{try_each}
import gleam/option.{None, Some, to_result}
import gleam/result.{map_error, replace, try}

/// A saved list and its ordered contents.
pub type ShoppingList {
  /// Build a shopping list from its persisted fields.
  ShoppingList(id: Int, name: String, items: List(String))
}

/// A lookup, constraint or query failure in the lists application.
pub type ListError {
  /// No shopping list has the supplied identifier.
  NoSuchList(id: Int)
  /// The database rejected an item over the permitted length.
  ItemTooLong
  /// Preserve the database failure for a query that did not complete.
  QueryFailed(error: Error(PostgresError))
}

/// Creates a list and its items in one transaction: when one item cannot
/// be saved, the database keeps nothing.
///
/// ```gleam
/// import lists/list_model.{create}
///
/// pub fn preview(database) {
///   create("Alex", ["notebook", "pen"], database)
/// }
/// ```
pub fn create(
  name: String,
  items: List(String),
  database: Connection,
) -> Result(ShoppingList, ListError) {
  let created =
    transaction(
      database,
      database: identity,
      rollback_also_failed: create_rollback_failure,
    )
    |> run_transaction(fn(connection) {
      use id <- try(add_list(name, connection))
      use Nil <- try(try_each(items, add_item(id, _, connection)))
      Ok(ShoppingList(id:, name:, items:))
    })
  case created {
    Ok(shopping_list) -> Ok(shopping_list)
    Error(error) -> handle_constraint_error(error)
  }
}

/// The list with `id`, and its items in the order they were added.
///
/// ```gleam
/// import lists/list_model.{get}
///
/// pub fn load_example(database) {
///   get(7, database)
/// }
/// ```
pub fn get(id: Int, database: Connection) -> Result(ShoppingList, ListError) {
  use found <- try(
    "SELECT name FROM lists WHERE id = $1"
    |> query
    |> named("lists.get_name")
    |> parameter(int, id)
    |> load_optional_row(single(text), database)
    |> map_error(QueryFailed),
  )
  case found {
    None -> Error(NoSuchList(id))
    Some(name) -> {
      use items <- try(
        "SELECT title FROM items WHERE list_id = $1 ORDER BY id"
        |> query
        |> named("lists.get_items")
        |> parameter(int, id)
        |> query.all(single(text), database)
        |> map_error(QueryFailed),
      )
      Ok(ShoppingList(id:, name:, items:))
    }
  }
}

/// The id and the name of each list, oldest first.
///
/// ```gleam
/// import lists/list_model.{all}
///
/// pub fn preview(database) {
///   all(database)
/// }
/// ```
pub fn all(database: Connection) -> Result(List(#(Int, String)), ListError) {
  "SELECT id, name FROM lists ORDER BY id"
  |> query
  |> named("lists.all")
  |> query.all(
    {
      use id <- column(int)
      use name <- column(text)
      row(#(id, name))
    },
    database,
  )
  |> map_error(QueryFailed)
}

/// The secret token of the share link of a list.
///
/// ```gleam
/// import lists/list_model.{create_share_token}
///
/// pub fn preview(database) {
///   create_share_token(7, database)
/// }
/// ```
pub fn create_share_token(
  id: Int,
  database: Connection,
) -> Result(String, ListError) {
  "SELECT share_token FROM lists WHERE id = $1"
  |> query
  |> named("lists.share_token")
  |> parameter(int, id)
  |> load_optional_row(single(text), database)
  |> map_error(QueryFailed)
  |> try(to_result(_, NoSuchList(id)))
}

fn add_list(
  name: String,
  database: Connection,
) -> Result(Int, Error(PostgresError)) {
  "INSERT INTO lists (name) VALUES ($1) RETURNING id"
  |> query
  |> named("lists.insert")
  |> parameter(text, name)
  |> one(single(int), database)
}

fn add_item(
  list_id: Int,
  title: String,
  database: Connection,
) -> Result(Nil, Error(PostgresError)) {
  "INSERT INTO items (list_id, title) VALUES ($1, $2)"
  |> query
  |> named("lists.insert_item")
  |> parameter(int, list_id)
  |> parameter(text, title)
  |> affected(database)
  |> replace(Nil)
}

fn handle_constraint_error(error) {
  case get_constraint_name(error) {
    Some("item_title_length") -> Error(ItemTooLong)
    _ -> Error(QueryFailed(error))
  }
}
