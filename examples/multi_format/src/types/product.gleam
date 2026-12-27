//// Product domain type
////
//// Pure domain type - no serialization logic.

/// A product with its identifier, display name and price.
pub type Product {
  /// Build a product from its decoded fields.
  Product(id: Int, name: String, price: Float, stock: Int)
}
