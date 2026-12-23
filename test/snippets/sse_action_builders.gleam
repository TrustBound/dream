//// SSE Action Builders
////
//// Example snippet showing how to create SSE loop actions.

import dream/servers/mist/sse.{
  type Action, create_continuation, create_continuation_with_selector,
  stop_connection,
}
import gleam/erlang/process.{new_selector}

pub fn build_actions() -> Result(Nil, Nil) {
  let _continue: Action(Int, String) = create_continuation(0)

  let selector = new_selector()
  let _continue_sel: Action(Int, String) =
    create_continuation_with_selector(0, selector)

  let _stop: Action(Int, String) = stop_connection()

  Ok(Nil)
}
