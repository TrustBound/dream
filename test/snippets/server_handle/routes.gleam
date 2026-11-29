//// Doc comment example: dream/servers/mist/server.listen_with_handle, the
//// route table.

import dream/http/request.{Get}
import dream/http/response.{text_response}
import dream/http/status
import dream/router.{route, router}

pub fn test_router() {
  router()
  |> route(method: Get, path: "/test", controller: index, middleware: [])
}

fn index(_request, _context, _services) {
  text_response(status.ok, "test passed")
}
