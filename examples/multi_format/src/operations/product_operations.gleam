//// Product operations - Business logic for product management
////
//// This module contains pure domain logic for product operations.
//// It returns Result types with dream.Error.

import dream/http/error.{type Error}
import dream_postgres/pool.{type Connection}
import models/product.{get, list} as _
import types/product.{type Product}

/// Get a product by ID
///
/// ```gleam
/// import operations/product_operations.{get_product}
///
/// pub fn load_example(database) {
///   get_product(7, database)
/// }
/// ```
pub fn get_product(id: Int, database: Connection) -> Result(Product, Error) {
  get(id, database)
}

/// List all products
///
/// ```gleam
/// import operations/product_operations.{find_products}
///
/// pub fn load_example(database) {
///   find_products(database)
/// }
/// ```
pub fn find_products(database: Connection) -> Result(List(Product), Error) {
  list(database)
}
