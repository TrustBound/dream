//// The product catalog. It stands in for a database: each read waits a set
//// time, as a query on a busy database can.

import dream_ets/config.{create, set_read_concurrency, set_string_key, value}
import dream_ets/operations.{get, set}
import dream_ets/table.{type EtsError, type Table}
import gleam/dynamic.{type Dynamic, properties}
import gleam/dynamic/decode.{type Decoder, field, success}
import gleam/erlang/process.{sleep}
import gleam/list.{try_each}
import gleam/option.{None, Some}
import gleam/result.{map, map_error, replace, try}
import gleam/string.{inspect}

/// A product with its identifier, display name and price.
pub type Product {
  /// Build a product from its decoded fields.
  Product(id: String, name: String, price_in_cents: Int)
}

/// Why a lookup in the product catalog failed.
pub type CatalogError {
  /// No product has this id
  UnknownProduct(id: String)
  /// An ETS operation failed
  StoreFailed(reason: String)
}

/// Products indexed by identifier in the backing store.
pub opaque type Catalog {
  Catalog(products: Table(String, Product), delay_milliseconds: Int)
}

/// Makes the catalog table with `products` in it. The process that calls
/// this function owns the table.
///
/// ```gleam
/// import catalog.{new}
///
/// pub fn preview(products) {
///   new("Alex", 25, products)
/// }
/// ```
pub fn new(
  name: String,
  delay_milliseconds: Int,
  products: List(Product),
) -> Result(Catalog, EtsError) {
  use table <- try(
    config.new(name)
    |> set_string_key()
    |> value(encode_product, product_decoder())
    |> set_read_concurrency(True)
    |> create(),
  )
  use Nil <- map(
    try_each(products, fn(product) { set(table, product.id, product) }),
  )
  Catalog(products: table, delay_milliseconds:)
}

/// The product with `id`. Slow: it waits `delay_milliseconds` first.
///
/// ```gleam
/// import catalog.{find_product}
///
/// pub fn load_example(catalog) {
///   find_product(catalog, "item-7")
/// }
/// ```
pub fn find_product(
  catalog: Catalog,
  id: String,
) -> Result(Product, CatalogError) {
  sleep(catalog.delay_milliseconds)
  find_catalog_entry(catalog, id)
}

/// Gives the product with `id` a new price
///
/// ```gleam
/// import catalog.{set_price}
///
/// pub fn change_example(catalog) {
///   set_price(catalog, "item-7", 995)
/// }
/// ```
pub fn set_price(
  catalog: Catalog,
  id: String,
  price_in_cents: Int,
) -> Result(Product, CatalogError) {
  use product <- try(find_product(catalog, id))
  let changed = Product(..product, price_in_cents:)
  set(catalog.products, id, changed)
  |> map_error(store_failed)
  |> replace(changed)
}

/// The text of an ETS error, for a `StoreFailed`
///
/// ```gleam
/// import catalog.{store_failed}
///
/// pub fn preview(error) {
///   store_failed(error)
/// }
/// ```
pub fn store_failed(error: EtsError) -> CatalogError {
  StoreFailed(reason: inspect(error))
}

/// A product as an Erlang map, for an ETS row
///
/// ```gleam
/// import catalog.{encode_product}
///
/// pub fn preview(product) {
///   encode_product(product)
/// }
/// ```
pub fn encode_product(product: Product) -> Dynamic {
  properties([
    #(dynamic.string("id"), dynamic.string(product.id)),
    #(dynamic.string("name"), dynamic.string(product.name)),
    #(dynamic.string("price_in_cents"), dynamic.int(product.price_in_cents)),
  ])
}

/// Reads a product from the map that `encode_product` makes
///
/// ```gleam
/// import catalog.{product_decoder}
///
/// pub fn preview() {
///   product_decoder()
/// }
/// ```
pub fn product_decoder() -> Decoder(Product) {
  use id <- field("id", decode.string)
  use name <- field("name", decode.string)
  use price_in_cents <- field("price_in_cents", decode.int)
  success(Product(id:, name:, price_in_cents:))
}

fn find_catalog_entry(catalog: Catalog, id: String) {
  case get(catalog.products, id) {
    Ok(Some(product)) -> Ok(product)
    Ok(None) -> Error(UnknownProduct(id:))
    Error(error) -> Error(store_failed(error))
  }
}
