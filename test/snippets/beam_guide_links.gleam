//// BEAM guide: a linked helper process, and a monitored one

import dream/http/response.{type Response, create_text_response}
import dream/http/status.{internal_server_error, ok, service_unavailable}
import gleam/erlang/process.{
  demonitor_process, new_selector, new_subject, receive, select_map,
  select_specific_monitor, selector_receive_forever, send, spawn, spawn_unlinked,
}

/// Wrong: `process.spawn` links the helper to the request process, so a
/// crash of the helper also ends the request
pub fn render_with_linked_helper(render: fn() -> String) -> Response {
  let reply = new_subject()
  spawn(fn() { send(reply, render()) })
  case receive(reply, within: 1000) {
    Ok(text) -> create_text_response(ok, text)
    Error(Nil) -> create_text_response(service_unavailable, "Too slow")
  }
}

/// Fix: start the helper unlinked and monitor it. A crash of the helper
/// is then a message.
pub fn render_with_monitored_helper(render: fn() -> String) -> Response {
  case run_in_helper(render) {
    Ok(text) -> create_text_response(ok, text)
    Error(Nil) ->
      create_text_response(internal_server_error, "The page did not render")
  }
}

/// Runs `work` in a new process. Returns `Error(Nil)` when that process
/// ends without an answer, for example when it crashes.
pub fn run_in_helper(work: fn() -> a) -> Result(a, Nil) {
  let reply = new_subject()
  let helper = spawn_unlinked(fn() { send(reply, work()) })
  let monitor = process.monitor(helper)
  let result =
    new_selector()
    |> select_map(reply, Ok)
    |> select_specific_monitor(monitor, fn(_down) { Error(Nil) })
    |> selector_receive_forever
  demonitor_process(monitor)
  result
}
