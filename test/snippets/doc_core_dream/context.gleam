//// Examples for the doc comments of the `dream/dream` functions, the context.

import gleam/option.{type Option}

pub type MyContext {
  MyContext(user: Option(String))
}
