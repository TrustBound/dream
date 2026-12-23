//// Streaming guide: upload checks
////
//// Controllers that check a streamed upload while they read it, as shown in
//// the "Handle Errors Gracefully" and "File Upload with Validation" sections
//// of docs/guides/streaming.md.

import dream/http/request.{type BodyReadError, type Request, Stream}
import dream/http/response.{
  type Response, create_json_response, create_text_response,
}
import dream/http/status.{
  bad_request, created, internal_server_error, ok, unprocessable_content,
}
import gleam/bit_array.{byte_size}
import gleam/int
import gleam/json.{object, string}
import gleam/result
import gleam/yielder.{type Step, type Yielder, Done, Next, prepend, try_fold}
import simplifile.{type FileError, append_bits, delete, write_bits}

const max_upload_bytes = 1_000_000

pub type UploadError {
  UploadTooLarge(limit: Int)
  UploadBroke(BodyReadError)
}

pub type ImageError {
  EmptyUpload
  InvalidFileType
  ImageUploadBroke(BodyReadError)
  SaveFailed(FileError)
}

pub type Services {
  Services(upload_path: String)
}

pub fn upload_stream(request: Request, _context, _services) -> Response {
  case request.body {
    Stream(stream) ->
      process_stream_safely(stream)
      |> handle_upload_result
    _ -> create_text_response(bad_request, "Expected streaming request")
  }
}

pub fn upload_image(
  request: Request,
  _context,
  services: Services,
) -> Response {
  case request.body {
    Stream(stream) ->
      validate_and_save_image(stream, services.upload_path)
      |> map_validation_result_to_response
    _ -> create_text_response(bad_request, "Expected file upload")
  }
}

fn process_stream_safely(
  stream: Yielder(Result(BitArray, BodyReadError)),
) -> Result(String, UploadError) {
  stream
  |> try_fold(0, add_chunk_size)
  |> result.map(format_bytes_message)
}

// An Error item means that the connection broke before the end of the body
fn add_chunk_size(
  total_bytes: Int,
  item: Result(BitArray, BodyReadError),
) -> Result(Int, UploadError) {
  use chunk <- result.try(result.map_error(item, UploadBroke))
  let new_total = total_bytes + byte_size(chunk)
  case new_total > max_upload_bytes {
    True -> Error(UploadTooLarge(limit: max_upload_bytes))
    False -> Ok(new_total)
  }
}

fn format_bytes_message(total_bytes: Int) -> String {
  "Processed " <> int.to_string(total_bytes) <> " bytes"
}

fn handle_upload_result(result: Result(String, UploadError)) -> Response {
  case result {
    Ok(message) -> create_text_response(ok, message)
    Error(UploadTooLarge(limit)) ->
      create_text_response(
        bad_request,
        "Upload is larger than " <> int.to_string(limit) <> " bytes",
      )
    Error(UploadBroke(_read_error)) ->
      create_text_response(bad_request, "The upload stopped before its end")
  }
}

fn validate_and_save_image(
  stream: Yielder(Result(BitArray, BodyReadError)),
  path: String,
) -> Result(String, ImageError) {
  use full_stream <- result.try(validate_image_header(yielder.step(stream)))
  save_to_storage(full_stream, path)
}

fn validate_image_header(
  step: Step(
    Result(BitArray, BodyReadError),
    Yielder(Result(BitArray, BodyReadError)),
  ),
) -> Result(Yielder(Result(BitArray, BodyReadError)), ImageError) {
  case step {
    Next(Ok(first_chunk), rest) -> validate_first_chunk(first_chunk, rest)
    Next(Error(read_error), _rest) -> Error(ImageUploadBroke(read_error))
    Done -> Error(EmptyUpload)
  }
}

fn check_is_valid_image(chunk: BitArray) -> Result(Nil, ImageError) {
  case is_valid_image(chunk) {
    True -> Ok(Nil)
    False -> Error(InvalidFileType)
  }
}

fn is_valid_image(chunk: BitArray) -> Bool {
  case chunk {
    // PNG
    <<0x89, 0x50, 0x4E, 0x47, _rest:bits>> -> True
    // JPEG
    <<0xFF, 0xD8, 0xFF, _rest:bits>> -> True
    _ -> False
  }
}

fn save_to_storage(
  stream: Yielder(Result(BitArray, BodyReadError)),
  path: String,
) -> Result(String, ImageError) {
  use _ <- result.try(write_bits(path, <<>>) |> result.map_error(SaveFailed))
  try_fold(stream, Nil, fn(_nothing, item) { append_item(path, item) })
  |> result.replace(path)
  |> result.try_recover(delete_partial_file(path, _))
}

fn append_item(
  path: String,
  item: Result(BitArray, BodyReadError),
) -> Result(Nil, ImageError) {
  use chunk <- result.try(result.map_error(item, ImageUploadBroke))
  append_bits(path, chunk) |> result.map_error(SaveFailed)
}

// Never keep part of an upload: delete the file, then give the error
fn delete_partial_file(
  path: String,
  error: ImageError,
) -> Result(String, ImageError) {
  use _ <- result.try(delete(path) |> result.map_error(SaveFailed))
  Error(error)
}

fn map_validation_result_to_response(
  result: Result(String, ImageError),
) -> Response {
  case result {
    Ok(path) ->
      create_json_response(
        created,
        json.to_string(object([#("path", string(path))])),
      )
    Error(InvalidFileType) ->
      create_text_response(unprocessable_content, "Invalid image format")
    Error(ImageUploadBroke(_read_error)) ->
      create_text_response(bad_request, "The upload stopped before its end")
    Error(_) -> create_text_response(internal_server_error, "Upload failed")
  }
}

fn validate_first_chunk(first_chunk, rest) {
  use _ <- result.try(check_is_valid_image(first_chunk))
  Ok(prepend(rest, Ok(first_chunk)))
}
