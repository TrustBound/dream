//// Shopping lists in PostgreSQL. Each function takes the connection as
//// its first parameter, so a test can give it a recorded connection.

import dream_errors.{type Error}
import dream_postgres/codec.{int, text}
import dream_postgres/error.{type PostgresError, get_constraint_name}
import dream_postgres/pool.{type Connection}
import dream_postgres/query.{affected, maybe_one, named, one, parameter, query}
import dream_postgres/row.{column, row, single}
import dream_postgres/transaction.{
  keep_both_errors, run_transaction, transaction,
}
import gleam/function
import gleam/list
import gleam/option.{None, Some}
import gleam/result

pub type ShoppingList {
  ShoppingList(id: Int, name: String, items: List(String))
}

pub type ListError {
  NoSuchList(id: Int)
  ItemTooLong
  QueryFailed(error: Error(PostgresError))
}

/// Creates a list and its items in one transaction: when one item cannot
/// be saved, the database keeps nothing.
pub fn create(
  db: Connection,
  name: String,
  items: List(String),
) -> Result(ShoppingList, ListError) {
  let created =
    transaction(
      db,
      database: function.identity,
      rollback_also_failed: keep_both_errors,
    )
    |> run_transaction(fn(connection) {
      use id <- result.try(insert_list(connection, name))
      use Nil <- result.try(
        list.try_each(items, insert_item(connection, id, _)),
      )
      Ok(ShoppingList(id:, name:, items:))
    })
  case created {
    Ok(shopping_list) -> Ok(shopping_list)
    Error(error) ->
      case get_constraint_name(error) {
        Some("item_title_length") -> Error(ItemTooLong)
        _ -> Error(QueryFailed(error))
      }
  }
}

/// The list with `id`, and its items in the order they were added.
pub fn get(db: Connection, id: Int) -> Result(ShoppingList, ListError) {
  use found <- result.try(
    "SELECT name FROM lists WHERE id = $1"
    |> query
    |> named("lists.get_name")
    |> parameter(int, id)
    |> maybe_one(single(text), db)
    |> result.map_error(QueryFailed),
  )
  case found {
    None -> Error(NoSuchList(id))
    Some(name) -> {
      use items <- result.try(
        "SELECT title FROM items WHERE list_id = $1 ORDER BY id"
        |> query
        |> named("lists.get_items")
        |> parameter(int, id)
        |> query.all(single(text), db)
        |> result.map_error(QueryFailed),
      )
      Ok(ShoppingList(id:, name:, items:))
    }
  }
}

/// The id and the name of each list, oldest first.
pub fn all(db: Connection) -> Result(List(#(Int, String)), ListError) {
  "SELECT id, name FROM lists ORDER BY id"
  |> query
  |> named("lists.all")
  |> query.all(
    {
      use id <- column(int)
      use name <- column(text)
      row(#(id, name))
    },
    db,
  )
  |> result.map_error(QueryFailed)
}

/// The secret token of the share link of a list.
pub fn share_token(db: Connection, id: Int) -> Result(String, ListError) {
  "SELECT share_token FROM lists WHERE id = $1"
  |> query
  |> named("lists.share_token")
  |> parameter(int, id)
  |> maybe_one(single(text), db)
  |> result.map_error(QueryFailed)
  |> result.try(option.to_result(_, NoSuchList(id)))
}

fn insert_list(
  db: Connection,
  name: String,
) -> Result(Int, Error(PostgresError)) {
  "INSERT INTO lists (name) VALUES ($1) RETURNING id"
  |> query
  |> named("lists.insert")
  |> parameter(text, name)
  |> one(single(int), db)
}

fn insert_item(
  db: Connection,
  list_id: Int,
  title: String,
) -> Result(Nil, Error(PostgresError)) {
  "INSERT INTO items (list_id, title) VALUES ($1, $2)"
  |> query
  |> named("lists.insert_item")
  |> parameter(int, list_id)
  |> parameter(text, title)
  |> affected(db)
  |> result.replace(Nil)
}
