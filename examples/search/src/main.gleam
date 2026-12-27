//// Notes with search: a Dream app that keeps its notes in a store, and a
//// copy of them in an OpenSearch index.
////
//// Start OpenSearch on port 9200, run it with `gleam run -m main`, then:
////
////   curl -i -X POST localhost:3000/notes -d '{"title":"Water the garden","body":"Every morning"}'
////   curl -i 'localhost:3000/search?q=garden'

import dream/servers/mist/server.{bind, listen}
import dream_opensearch/client.{describe_error}
import gleam/io.{println_error}
import gleam/result.{map_error, replace, try}
import notes/router.{create_router}
import notes/search_index.{require_index}
import notes/services.{type Services}

/// Start the main application and listen for incoming requests.
///
/// ```gleam
/// import main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() -> Nil {
  case start_services() {
    Ok(services) -> start_server(services)
    Error(message) -> println_error("The notes app did not start: " <> message)
  }
}

/// Starts the store, and creates the index when it does not exist. The app
/// does not start without its index.
fn start_services() -> Result(Services, String) {
  let opensearch = services.opensearch_client()
  use started <- try(services.start_services("notes", opensearch))
  require_index(started.index, started.opensearch)
  |> replace(started)
  |> map_error(describe_error)
}

fn start_server(services: Services) -> Nil {
  let assert Ok(Nil) =
    server.server()
    |> server.services(services)
    |> server.router(create_router())
    |> bind("localhost")
    |> listen(3000)
  Nil
}
