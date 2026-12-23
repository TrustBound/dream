//// Public API rule 6, what not to do: the public name is an alias of a type
//// of a hidden module. snippets/public_api/pool_message stands in for that
//// hidden module.

import gleam/erlang/process.{type Name}
import snippets/public_api/pool_message.{type PoolMessage}

pub type Settings {
  Settings(size: Int)
}

pub type PoolName =
  Name(PoolMessage(Settings))
