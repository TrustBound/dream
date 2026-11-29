//// Example for the doc comment of `dream/dream.get_context`.

import dream/dream
import dream/servers/mist/server.{context, server}
import gleam/option.{None}
import snippets/doc_core_dream/context.{type MyContext, MyContext}

pub fn configured_context() -> MyContext {
  let app = server() |> context(MyContext(user: None))
  let request_context = dream.get_context(app)
  request_context
}
