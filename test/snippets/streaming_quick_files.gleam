//// Streaming quick reference: saving and checking uploads
////
//// Controllers that save a streamed upload to a file and check its first
//// chunk, as shown in the Recipes section of docs/reference/streaming-api.md.

import dream/http/request.{type BodyReadError, type Request, Stream}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{
  bad_request, created, internal_server_error, ok, unprocessable_content,
}
import gleam/io.{println_error}
import gleam/result
import gleam/string.{inspect}
import gleam/yielder.{type Yielder, Done, Next, prepend, step, try_fold}
import simplifile.{type FileError, append_bits, delete, write_bits}

pub type Services {
  Services(upload_path: String)
}

pub type UploadError {
  EmptyUpload
  InvalidFileType
  // The connection broke before the client sent the whole body
  UploadBroke(BodyReadError)
  SaveFailed(FileError)
}

pub fn save_upload(request: Request, _context, services: Services) -> Response {
  case request.body {
    Stream(stream) -> save_stream_to_disk(stream, services.upload_path)
    _ -> create_text_response(bad_request, "Expected file upload")
  }
}

pub fn upload_image(
  request: Request,
  _context,
  services: Services,
) -> Response {
  case request.body {
    Stream(stream) ->
      validate_and_save(stream, services.upload_path)
      |> create_image_response
    _ -> create_text_response(bad_request, "Expected image upload")
  }
}

fn save_stream_to_disk(
  stream: Yielder(Result(BitArray, BodyReadError)),
  file_path: String,
) -> Response {
  case write_stream_to_file(stream, file_path) {
    Ok(Nil) -> create_text_response(ok, "File saved: " <> file_path)
    Error(UploadBroke(_read_error)) ->
      create_text_response(bad_request, "The upload stopped before its end")
    Error(reason) -> handle_save_error(reason)
  }
}

// Writes each chunk. On an error, deletes the partial file.
fn write_stream_to_file(
  stream: Yielder(Result(BitArray, BodyReadError)),
  file_path: String,
) -> Result(Nil, UploadError) {
  use _ <- result.try(
    write_bits(file_path, <<>>) |> result.map_error(SaveFailed),
  )
  try_fold(stream, Nil, fn(_nothing, item) { append_item(file_path, item) })
  |> result.try_recover(delete_partial_file(file_path, _))
}

fn append_item(
  file_path: String,
  item: Result(BitArray, BodyReadError),
) -> Result(Nil, UploadError) {
  use chunk <- result.try(result.map_error(item, UploadBroke))
  append_bits(file_path, chunk) |> result.map_error(SaveFailed)
}

fn delete_partial_file(
  file_path: String,
  error: UploadError,
) -> Result(Nil, UploadError) {
  use _ <- result.try(delete(file_path) |> result.map_error(SaveFailed))
  Error(error)
}

fn validate_and_save(
  stream: Yielder(Result(BitArray, BodyReadError)),
  file_path: String,
) -> Result(Nil, UploadError) {
  // Check the first chunk for magic bytes
  case step(stream) {
    Next(Ok(first_chunk), rest) -> save_if_image(first_chunk, rest, file_path)
    Next(Error(read_error), _rest) -> Error(UploadBroke(read_error))
    Done -> Error(EmptyUpload)
  }
}

fn save_if_image(
  first_chunk: BitArray,
  rest: Yielder(Result(BitArray, BodyReadError)),
  file_path: String,
) -> Result(Nil, UploadError) {
  case is_valid_image_header(first_chunk) {
    // Put the first chunk back in front of the rest of the stream
    True ->
      prepend(rest, Ok(first_chunk))
      |> write_stream_to_file(file_path)
    False -> Error(InvalidFileType)
  }
}

fn is_valid_image_header(chunk: BitArray) -> Bool {
  case chunk {
    // PNG
    <<0x89, 0x50, 0x4E, 0x47, _rest:bits>> -> True
    // JPEG
    <<0xFF, 0xD8, 0xFF, _rest:bits>> -> True
    _ -> False
  }
}

fn create_image_response(result: Result(Nil, UploadError)) -> Response {
  case result {
    Ok(Nil) -> create_text_response(created, "Image saved")
    Error(InvalidFileType) ->
      create_text_response(unprocessable_content, "Not an image")
    Error(EmptyUpload) -> create_text_response(bad_request, "Empty upload")
    Error(UploadBroke(_read_error)) ->
      create_text_response(bad_request, "The upload stopped before its end")
    Error(SaveFailed(_reason)) ->
      create_text_response(internal_server_error, "Upload failed")
  }
}

fn handle_save_error(reason) {
  println_error("Upload failed. " <> inspect(reason))
  create_text_response(internal_server_error, "Save failed")
}
