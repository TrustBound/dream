import dream/http/response.{create_binary_response, create_empty_response}
import dream/http/status.{not_found, ok}
import gleam/io.{println_error}
import simplifile.{describe_error, read_bits}

pub fn serve_image(_request, _context, _services) {
  case read_bits("logo.png") {
    Ok(image_data) -> create_binary_response(ok, image_data, "image/png")
    Error(reason) -> {
      println_error("Cannot read the logo. " <> describe_error(reason))
      create_empty_response(not_found)
    }
  }
}
