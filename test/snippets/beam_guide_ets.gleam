//// BEAM guide: who owns an ETS table

import gleam/otp/actor.{
  type StartResult, initialised, new_with_initialiser, returning, start,
}
import snippets/beam_guide_cache.{type Table, insert, new_table}

/// Wrong: called from a request, the request process owns the table, and
/// the table goes away when the request ends
pub fn cache_for_request() -> Table {
  let table = new_table()
  insert(table, "sku-1", 100)
  table
}

/// Fix: start a process at startup that owns the table, and keep it
/// running. Give the table to the requests in your services.
pub fn start_table_owner() -> StartResult(Table) {
  new_with_initialiser(1000, fn(_subject) {
    let table = new_table()
    insert(table, "sku-1", 100)
    initialised(Nil)
    |> returning(table)
    |> Ok
  })
  |> start
}
