//// Product model - data operations only
////
//// This module handles database operations and returns domain types.
//// All presentation concerns are handled in the view layer.

import dream/http/error.{type Error, InternalServerError, NotFound}
import dream_errors
import dream_postgres/error.{type PostgresError} as _
import dream_postgres/pool.{type Connection}
import gleam/list
import gleam/result
import sql
import types/product.{type Product, Product}

/// Get a single product by ID
pub fn get(db: Connection, id: Int) -> Result(Product, Error) {
  sql.get_product(db, id)
  |> result.map(row_to_product)
  |> result.map_error(to_http_error)
}

/// List all products
pub fn list(db: Connection) -> Result(List(Product), Error) {
  sql.list_products(db)
  |> result.map(list.map(_, row_to_product_list))
  |> result.map_error(to_http_error)
}

// Private helpers - all named functions

fn row_to_product(row: sql.GetProductRow) -> Product {
  Product(id: row.id, name: row.name, price: row.price, stock: row.stock)
}

fn row_to_product_list(row: sql.ListProductsRow) -> Product {
  Product(id: row.id, name: row.name, price: row.price, stock: row.stock)
}

/// A query that finds no row is a 404. Every other failure is a 500.
fn to_http_error(error: dream_errors.Error(PostgresError)) -> Error {
  case error {
    dream_errors.NotFound(..) -> NotFound("Product not found")
    _ -> InternalServerError("Database error")
  }
}
