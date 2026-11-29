//// Example for the doc comment of `dream/dream.get_services`.

import dream/dream
import dream/servers/mist/server.{server, services}
import snippets/doc_core_dream/services.{type MyServices, my_services}

pub fn configured_services() -> MyServices {
  let app = server() |> services(my_services())
  // Returns my_services(); without services(), it returns EmptyServices
  dream.get_services(app)
}
