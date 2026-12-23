import dream/http/response.{create_text_response}
import dream/http/status.{ok}

pub fn healthcheck(_request, _context, _services) {
  create_text_response(ok, "OK")
}
