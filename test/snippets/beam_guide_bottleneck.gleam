//// BEAM guide: one process that every request calls, and an ETS table

import gleam/erlang/process.{type Subject, call, send}
import gleam/otp/actor.{type StartResult, continue, new, on_message, start}
import snippets/beam_guide_cache.{type Table, lookup}

pub type PriceMessage {
  GetPrice(sku: String, reply: Subject(Result(Int, Nil)))
}

/// Wrong: one process looks up the price for every request
pub fn start_price_server(
  lookup_price: fn(String) -> Result(Int, Nil),
) -> StartResult(Subject(PriceMessage)) {
  new(Nil)
  |> on_message(fn(state, message) {
    case message {
      GetPrice(sku, reply) -> {
        send(reply, lookup_price(sku))
        continue(state)
      }
    }
  })
  |> start
}

/// Each request calls the price server, and waits its turn
pub fn price(prices: Subject(PriceMessage), sku: String) -> Result(Int, Nil) {
  call(prices, waiting: 1000, sending: GetPrice(sku, _))
}

/// Fix: each request reads the table itself, so no request waits for
/// another one
pub fn price_from_table(table: Table, sku: String) -> Result(Int, Nil) {
  lookup(table, sku)
}
