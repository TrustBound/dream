//// Example for the doc comment of `dream/dream.get_max_body_size`.

import dream/dream
import dream/servers/mist/server.{max_body_size, server}

pub fn configured_max_body_size() -> Int {
  let app = server() |> max_body_size(5_000_000)
  dream.get_max_body_size(app)
  // Returns 5_000_000
}
