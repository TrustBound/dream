import dream/http/response.{create_text_response}
import dream/http/status.{ok}

pub fn index(_request, _context, _services) {
  create_text_response(ok, "Hello, World!")
}
