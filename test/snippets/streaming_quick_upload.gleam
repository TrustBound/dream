//// Streaming quick reference: Upload File (Ingress)
////
//// A streaming route and a controller that counts the uploaded bytes, as
//// shown in the Recipes section of docs/reference/streaming-api.md.

import dream/http/request.{type BodyReadError, type Request, Post, Stream}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{bad_request, ok}
import dream/router.{type Router, route_stream, router}
import gleam/bit_array.{byte_size}
import gleam/int.{to_string}
import gleam/result.{map}
import gleam/yielder.{try_fold}

// Router
pub fn create_router() -> Router(context, services) {
  router()
  |> route_stream(
    method: Post,
    path: "/upload",
    controller: upload_file,
    middleware: [],
  )
}

// Controller
pub fn upload_file(request: Request, _context, _services) -> Response {
  case request.body {
    Stream(stream) ->
      try_fold(stream, 0, add_chunk_size)
      |> respond_with_total
    _ -> create_text_response(bad_request, "Expected streaming upload")
  }
}

fn respond_with_total(counted: Result(Int, BodyReadError)) -> Response {
  case counted {
    Ok(total_bytes) ->
      create_text_response(
        ok,
        "Uploaded " <> to_string(total_bytes) <> " bytes",
      )
    // The connection broke before the client sent the whole body
    Error(_read_error) ->
      create_text_response(bad_request, "The upload stopped before its end")
  }
}

fn add_chunk_size(
  total_bytes: Int,
  item: Result(BitArray, BodyReadError),
) -> Result(Int, BodyReadError) {
  use chunk <- map(item)
  total_bytes + byte_size(chunk)
}
