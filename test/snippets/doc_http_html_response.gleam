import dream/http/response.{create_html_response}
import dream/http/status.{ok}

pub fn index(_request, _context, _services) {
  let html =
    "
    <!DOCTYPE html>
    <html>
      <body><h1>Welcome</h1></body>
    </html>
  "

  create_html_response(ok, html)
}
