//// Example for the doc comment of `dream/dream.get_bind_interface`.

import dream/dream
import dream/servers/mist/server.{bind, server}
import gleam/option.{None, Some}

pub fn bind_status() -> String {
  let app = server() |> bind("0.0.0.0")
  case dream.get_bind_interface(app) {
    Some(interface) -> "Will bind to " <> interface
    None -> "Will use the default interface"
  }
}
