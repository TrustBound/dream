//// The services of the shop: the catalog, the product cache and the clock.
//// One process owns the two ETS tables and lives as long as the app.

import catalog.{type Catalog, Product}
import clock.{type Clock}
import gleam/erlang/process.{
  type Subject, new_subject, receive, receive_forever, send, spawn,
}
import gleam/result.{flatten, is_ok, map, map_error, replace_error, try}
import gleam/string.{inspect}
import gleam/time/duration.{type Duration}
import product_cache.{type ProductCache, new}

/// The request handlers share the catalog, product cache and clock.
pub type Services {
  /// Provide the catalog, product cache and clock to the controllers.
  Services(
    catalog: Catalog,
    cache: ProductCache,
    clock: Clock,
    /// Send `Nil` here to stop the process that owns the tables
    table_owner: Subject(Nil),
  )
}

/// Cache lifetime and storage settings for a catalog instance.
pub type Settings {
  /// Cache lifetime and storage settings for a catalog instance.
  Settings(
    /// The start of the name of each table
    table_prefix: String,
    /// How long each read of the catalog waits
    catalog_delay_milliseconds: Int,
    /// How long the cache keeps a product
    time_to_live: Duration,
    clock: Clock,
  )
}

/// Starts the process that owns the tables, and gives the services that
/// hold them.
///
/// ```gleam
/// import services.{start_services}
///
/// pub fn configure_application(settings) {
///   start_services(settings)
/// }
/// ```
pub fn start_services(settings: Settings) -> Result(Services, String) {
  let reply = new_subject()
  spawn(fn() { own_tables(settings, reply) })
  receive(reply, within: 5000)
  |> replace_error("The table owner did not start in 5 seconds")
  |> flatten
}

/// Stops the process that owns the tables. The tables go away with it.
///
/// ```gleam
/// import services.{stop_services}
///
/// pub fn configure_application(services) {
///   stop_services(services)
/// }
/// ```
pub fn stop_services(services: Services) -> Nil {
  send(services.table_owner, Nil)
}

/// Runs in the owner process: makes the tables, sends the services back,
/// and waits for the stop message. The tables live while this process
/// lives.
fn own_tables(settings: Settings, reply: Subject(Result(Services, String))) {
  let stop = new_subject()
  let started = create_services(settings, stop)
  send(reply, started)
  case is_ok(started) {
    True -> receive_forever(stop)
    False -> Nil
  }
}

fn create_services(
  settings: Settings,
  stop: Subject(Nil),
) -> Result(Services, String) {
  use catalog <- try(
    catalog.new(
      settings.table_prefix <> "_catalog",
      settings.catalog_delay_milliseconds,
      starting_products(),
    )
    |> map_error(inspect),
  )
  use cache <- map(
    new(settings.table_prefix <> "_cache", settings.time_to_live)
    |> map_error(inspect),
  )
  Services(catalog:, cache:, clock: settings.clock, table_owner: stop)
}

fn starting_products() {
  [
    Product(id: "lamp", name: "Desk lamp", price_in_cents: 4500),
    Product(id: "mug", name: "Coffee mug", price_in_cents: 1200),
    Product(id: "chair", name: "Office chair", price_in_cents: 18_900),
  ]
}
