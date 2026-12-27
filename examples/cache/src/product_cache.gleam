//// A read-through cache of products, with expiry. It keeps each product
//// that it reads from the catalog in an ETS table for a set time.

import catalog.{type Catalog, type CatalogError, type Product}
import dream_ets/config.{create, set_read_concurrency, set_string_key, value}
import dream_ets/operations.{delete, get, set}
import dream_ets/table.{type EtsError, type Table}
import gleam/dynamic.{type Dynamic, properties, string}
import gleam/dynamic/decode.{type Decoder, field, success}
import gleam/option.{None, Some}
import gleam/order.{Eq, Gt, Lt}
import gleam/result.{map, map_error, replace, try}
import gleam/time/duration.{type Duration}
import gleam/time/timestamp.{
  type Timestamp, add, compare, from_unix_seconds_and_nanoseconds,
  to_unix_seconds_and_nanoseconds,
}

/// Where the product came from
pub type Lookup {
  /// From the cache: the catalog did not run
  Hit(product: Product)
  /// From the catalog: the cache now holds the product
  Miss(product: Product)
}

/// Previously loaded products with their expiry times.
pub opaque type ProductCache {
  ProductCache(entries: Table(String, Entry), time_to_live: Duration)
}

type Entry {
  Entry(product: Product, expires_at: Timestamp)
}

/// Makes the cache table. The process that calls this function owns the
/// table. Each entry stays for `time_to_live`.
///
/// ```gleam
/// import product_cache.{new}
///
/// pub fn preview(time_to_live) {
///   new("Alex", time_to_live)
/// }
/// ```
pub fn new(
  name: String,
  time_to_live: Duration,
) -> Result(ProductCache, EtsError) {
  config.new(name)
  |> set_string_key()
  |> value(encode_entry, entry_decoder())
  |> set_read_concurrency(True)
  |> create()
  |> map(fn(entries) { ProductCache(entries:, time_to_live:) })
}

/// The product with `id`: from the cache while its entry is fresh at `now`,
/// otherwise from the catalog, and then into the cache.
///
/// ```gleam
/// import product_cache.{find_product}
///
/// pub fn load_example(cache, catalog, now) {
///   find_product(cache, catalog, "item-7", now)
/// }
/// ```
pub fn find_product(
  cache: ProductCache,
  catalog: Catalog,
  id: String,
  now: Timestamp,
) -> Result(Lookup, CatalogError) {
  case get(cache.entries, id) {
    Ok(Some(entry)) -> handle_entry(cache, catalog, id, entry, now)
    Ok(None) -> load_product(cache, catalog, id, now)
    Error(error) -> Error(catalog.store_failed(error))
  }
}

/// Removes the entry of `id`, so that the next read gets the product from
/// the catalog. Call it after each write to the catalog.
///
/// ```gleam
/// import product_cache.{remove_product}
///
/// pub fn change_example(cache) {
///   remove_product(cache, "item-7")
/// }
/// ```
pub fn remove_product(
  cache: ProductCache,
  id: String,
) -> Result(Nil, CatalogError) {
  delete(cache.entries, id)
  |> map_error(catalog.store_failed)
}

fn handle_entry(
  cache: ProductCache,
  catalog: Catalog,
  id: String,
  entry: Entry,
  now: Timestamp,
) -> Result(Lookup, CatalogError) {
  case compare(now, entry.expires_at) {
    Lt -> Ok(Hit(entry.product))
    Eq | Gt -> load_product(cache, catalog, id, now)
  }
}

fn load_product(
  cache: ProductCache,
  catalog: Catalog,
  id: String,
  now: Timestamp,
) -> Result(Lookup, CatalogError) {
  use product <- try(catalog.find_product(catalog, id))
  let entry = Entry(product:, expires_at: add(now, cache.time_to_live))
  set(cache.entries, id, entry)
  |> map_error(catalog.store_failed)
  |> replace(Miss(product))
}

fn encode_entry(entry: Entry) -> Dynamic {
  let #(seconds, nanoseconds) =
    to_unix_seconds_and_nanoseconds(entry.expires_at)
  properties([
    #(string("product"), catalog.encode_product(entry.product)),
    #(string("expires_at_seconds"), dynamic.int(seconds)),
    #(string("expires_at_nanoseconds"), dynamic.int(nanoseconds)),
  ])
}

fn entry_decoder() -> Decoder(Entry) {
  use product <- field("product", catalog.product_decoder())
  use seconds <- field("expires_at_seconds", decode.int)
  use nanoseconds <- field("expires_at_nanoseconds", decode.int)
  let expires_at = from_unix_seconds_and_nanoseconds(seconds, nanoseconds)
  success(Entry(product:, expires_at:))
}
