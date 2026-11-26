//// Product operations - Business logic for product management
////
//// This module contains pure domain logic for product operations.
//// It calls the functions that dream_model generated in models/product,
//// which return data errors, and maps them to Dream errors with the texts
//// for the client.

import dream/http/error.{from_shared}
import dream_errors
import dream_postgres/client.{type Connection}
import gleam/result.{map_error}
import models/product.{type Product, type ProductCause, get, list}

/// Get a product by ID
pub fn get_product(db: Connection, id: Int) -> Result(Product, error.Error) {
  get(db, id)
  |> map_error(product_error)
}

/// List all products
pub fn list_products(db: Connection) -> Result(List(Product), error.Error) {
  list(db)
  |> map_error(product_error)
}

/// The Dream error of a model error. A missing row keeps its own text.
/// Every other error goes through `error.from_shared`, which never shows
/// the developer message of the model error.
fn product_error(model_error: dream_errors.Error(ProductCause)) -> error.Error {
  case model_error {
    dream_errors.NotFound(..) -> error.NotFound("Product not found")
    dream_errors.Conflict(..)
    | dream_errors.Invalid(..)
    | dream_errors.Unavailable(..)
    | dream_errors.Timeout(..)
    | dream_errors.Failed(..) -> from_shared(model_error)
  }
}
