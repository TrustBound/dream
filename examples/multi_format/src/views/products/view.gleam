//// Product view - presentation logic for products
////
//// Pure formatting functions: Product → String
//// No Result types, no Response types, no error handling.

import gleam/float
import gleam/int
import gleam/json.{type Json, array, object, string}
import gleam/list
import gleam/option.{None}
import gleam/yielder.{type Yielder, from_list}
import sql.{
  type GetProductRow, type ListProductsRow, GetProductRow, ListProductsRow,
}
import types/product.{type Product}
import views/products/templates/card
import views/products/templates/index as index_view
import views/products/templates/show as show_view

/// Format single product as JSON string
///
/// ```gleam
/// import views/products/view.{record_to_json}
///
/// pub fn render_example(product) {
///   record_to_json(product)
/// }
/// ```
pub fn record_to_json(product: Product) -> String {
  to_json_object(product)
  |> json.to_string()
}

/// Format single product as HTML string
///
/// ```gleam
/// import views/products/view.{record_to_html}
///
/// pub fn render_example(product) {
///   record_to_html(product)
/// }
/// ```
pub fn record_to_html(product: Product) -> String {
  product_to_sql_row(product)
  |> show_view.render
}

/// Format single product as HTMX partial string
///
/// ```gleam
/// import views/products/view.{record_to_htmx}
///
/// pub fn render_example(product) {
///   record_to_htmx(product)
/// }
/// ```
pub fn record_to_htmx(product: Product) -> String {
  product_to_sql_row(product)
  |> card.render
}

/// Format single product as CSV row string
///
/// ```gleam
/// import views/products/view.{records_to_csv}
///
/// pub fn render_example(product) {
///   records_to_csv(product)
/// }
/// ```
pub fn records_to_csv(product: Product) -> String {
  int.to_string(product.id)
  <> ","
  <> product.name
  <> ","
  <> float.to_string(product.price)
  <> ","
  <> int.to_string(product.stock)
}

/// Format list of products as JSON array string
///
/// ```gleam
/// import views/products/view.{list_to_json}
///
/// pub fn render_example(products) {
///   list_to_json(products)
/// }
/// ```
pub fn list_to_json(products: List(Product)) -> String {
  list.map(products, to_json_object)
  |> array(from: _, of: identity)
  |> json.to_string()
}

/// Format list of products as HTML string
///
/// ```gleam
/// import views/products/view.{list_to_html}
///
/// pub fn render_example(products) {
///   list_to_html(products)
/// }
/// ```
pub fn list_to_html(products: List(Product)) -> String {
  list.map(products, product_to_sql_row_list)
  |> index_view.render
}

/// Format list of products as CSV stream
///
/// ```gleam
/// import views/products/view.{list_to_csv_stream}
///
/// pub fn render_example(products) {
///   list_to_csv_stream(products)
/// }
/// ```
pub fn list_to_csv_stream(products: List(Product)) -> Yielder(BitArray) {
  let header = "id,name,price,stock\n"
  from_list([header, ..list.map(products, product_to_csv_row)])
  |> yielder.map(string_to_bit_array)
}

// Private helpers - all named functions

fn to_json_object(p: Product) -> Json {
  object([
    #("id", json.int(p.id)),
    #("name", string(p.name)),
    #("price", json.float(p.price)),
    #("stock", json.int(p.stock)),
  ])
}

fn product_to_csv_row(p: Product) -> String {
  int.to_string(p.id)
  <> ","
  <> p.name
  <> ","
  <> float.to_string(p.price)
  <> ","
  <> int.to_string(p.stock)
  <> "\n"
}

fn string_to_bit_array(s: String) -> BitArray {
  <<s:utf8>>
}

fn identity(x: a) -> a {
  x
}

// Adapter functions for Matcha templates (they expect SQL row types)
fn product_to_sql_row(product: Product) -> GetProductRow {
  GetProductRow(
    id: product.id,
    name: product.name,
    price: product.price,
    stock: product.stock,
    created_at: None,
  )
}

fn product_to_sql_row_list(product: Product) -> ListProductsRow {
  ListProductsRow(
    id: product.id,
    name: product.name,
    price: product.price,
    stock: product.stock,
    created_at: None,
  )
}
