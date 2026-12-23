//// Product model - data operations only
////
//// This module handles database operations and returns domain types.
//// All presentation concerns are handled in the view layer.

import dream/http/error.{type Error, InternalServerError, NotFound}
import dream_errors
import dream_postgres/error.{type PostgresError} as _
import dream_postgres/pool.{type Connection}
import gleam/list
import gleam/result.{map, map_error}
import sql.{type GetProductRow, type ListProductsRow, find_products, get_product}
import types/product.{type Product, Product}

/// Get a single product by ID
///
/// ```gleam
/// import models/product.{get}
///
/// pub fn load_example(database) {
///   get(7, database)
/// }
/// ```
pub fn get(id: Int, database: Connection) -> Result(Product, Error) {
  get_product(id, database)
  |> map(row_to_product)
  |> map_error(error_to_http_error)
}

/// List all products
///
/// ```gleam
/// import models/product.{list}
///
/// pub fn load_example(database) {
///   list(database)
/// }
/// ```
pub fn list(database: Connection) -> Result(List(Product), Error) {
  find_products(database)
  |> map(list.map(_, row_to_product_list))
  |> map_error(error_to_http_error)
}

// Private helpers - all named functions

fn row_to_product(row: GetProductRow) -> Product {
  Product(id: row.id, name: row.name, price: row.price, stock: row.stock)
}

fn row_to_product_list(row: ListProductsRow) -> Product {
  Product(id: row.id, name: row.name, price: row.price, stock: row.stock)
}

/// A query that finds no row is a 404. Every other failure is a 500.
fn error_to_http_error(error: dream_errors.Error(PostgresError)) -> Error {
  case error {
    dream_errors.NotFound(..) -> NotFound("Product not found")
    _ -> InternalServerError("Database error")
  }
}
