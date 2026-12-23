import dream/context.{type AppContext}
import dream/errors.{body_text_error_to_error}
import dream/http/api.{
  type Request, type Response, bad_request, create_json_response, created,
  internal_server_error,
}
import dream/http/request.{type BodyTextError, get_body_as_string}
import dream_errors.{get_message}
import gleam/bit_array.{base16_encode, byte_size, from_string, slice}
import gleam/io.{println_error}
import gleam/json.{object, to_string}
import gleam/list.{filter_map, first, last}
import gleam/option.{to_result}
import gleam/result.{map_error, or, replace_error, try, unwrap}
import gleam/string.{
  concat, contains, ends_with, lowercase, split, split_once, to_graphemes,
}
import simplifile.{describe_error, write_bits}

pub type MultipartError {
  InvalidMultipart
  UnreadableBody(BodyTextError)
}

pub type FileData {
  FileData(original_name: String, content: BitArray, content_type: String)
}

// ============================================================================
// Helpers for the examples
// ============================================================================

/// The services of the file upload examples.
pub type Services {
  Services(upload_directory: String)
}

const safe_characters =
  "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-"

pub fn invalid_upload_response(
  reason: MultipartError,
  noun: String,
) -> Response {
  case reason {
    InvalidMultipart ->
      create_json_response(
        bad_request,
        to_string(object([#("error", json.string("Invalid " <> noun))])),
      )
    UnreadableBody(failure) -> {
      let message = get_message(body_text_error_to_error(failure))
      create_json_response(
        bad_request,
        to_string(object([#("error", json.string(message))])),
      )
    }
  }
}

pub fn upload(
  request: Request,
  _context: AppContext,
  services: Services,
) -> Response {
  case parse_multipart(request) {
    Ok(file_data) -> save_file(file_data, services.upload_directory)
    Error(reason) -> invalid_upload_response(reason, "file")
  }
}

pub fn save_file(file_data: FileData, directory: String) -> Response {
  let filename = generate_filename(file_data.original_name)
  let path = directory <> "/" <> filename

  case write_bits(path, file_data.content) {
    Ok(_) -> create_json_response(created, success_json(filename))
    Error(reason) -> {
      println_error("Upload storage failed. " <> describe_error(reason))

      create_json_response(
        internal_server_error,
        "{\"error\": \"Save failed\"}",
      )
    }
  }
}

/// Read the first file from a multipart/form-data request body.
///
/// Dream has no multipart parser. This minimal one is enough for the guide's
/// examples. It reads the body with `get_body_as_string`, so it only handles
/// files whose content is valid UTF-8: a binary upload arrives as `Bytes`
/// and returns a typed body read failure here.
pub fn parse_multipart(request: Request) -> Result(FileData, MultipartError) {
  use files <- try(parse_multipart_files(request))
  first(files) |> replace_error(InvalidMultipart)
}

/// Read every file from a multipart/form-data request body.
pub fn parse_multipart_files(
  request: Request,
) -> Result(List(FileData), MultipartError) {
  use content_type <- try(to_result(request.content_type, InvalidMultipart))
  use #(_, boundary) <- try(
    split_once(content_type, "boundary=") |> replace_error(InvalidMultipart),
  )
  use body <- try(get_body_as_string(request) |> map_error(UnreadableBody))
  let files =
    body
    |> split("--" <> boundary)
    |> filter_map(parse_part)
  require_files(files) |> replace_error(InvalidMultipart)
}

/// Make a random file name that keeps the original extension.
pub fn generate_filename(original_name: String) -> String {
  let unique_id = lowercase(base16_encode(random_bytes(16)))
  unique_id <> get_extension(original_name)
}

/// Replace every character that is not a letter, digit, dot, underscore or
/// dash with an underscore.
pub fn sanitize_filename(filename: String) -> String {
  filename
  |> to_graphemes()
  |> list.map(replace_unsafe_character)
  |> concat()
}

fn success_json(filename: String) -> String {
  object([#("filename", json.string(filename))])
  |> to_string()
}

fn require_files(files: List(FileData)) -> Result(List(FileData), Nil) {
  case files {
    [] -> Error(Nil)
    _ -> Ok(files)
  }
}

fn parse_part(part: String) -> Result(FileData, Nil) {
  use #(head, content) <- try(split_once(part, "\r\n\r\n"))
  use filename <- try(get_quoted_parameter(head, "filename=\""))
  let content_type =
    get_part_header(head, "Content-Type: ")
    |> unwrap("application/octet-stream")
  Ok(FileData(
    original_name: filename,
    content: drop_line_end(content),
    content_type: content_type,
  ))
}

fn get_quoted_parameter(head: String, prefix: String) -> Result(String, Nil) {
  use #(_, rest) <- try(split_once(head, prefix))
  use #(value, _) <- try(split_once(rest, "\""))
  Ok(value)
}

fn get_part_header(head: String, prefix: String) -> Result(String, Nil) {
  use #(_, rest) <- try(split_once(head, prefix))
  split_once(rest, "\r\n")
  |> result.map(fn(pair) { pair.0 })
  |> or(Ok(rest))
}

fn drop_line_end(content: String) -> BitArray {
  let bytes = from_string(content)
  let size = byte_size(bytes)
  case ends_with(content, "\r\n") {
    True -> slice(bytes, 0, size - 2) |> unwrap(bytes)
    False -> bytes
  }
}

fn get_extension(filename: String) -> String {
  case split(filename, ".") {
    [_, _, ..] as parts -> "." <> sanitize_filename(last_part(parts))
    _ -> ""
  }
}

fn last_part(parts: List(String)) -> String {
  last(parts) |> unwrap("")
}

fn replace_unsafe_character(character: String) -> String {
  case contains(safe_characters, character) {
    True -> character
    False -> "_"
  }
}

/// Random bytes from Erlang's crypto module.
@external(erlang, "crypto", "strong_rand_bytes")
fn random_bytes(count: Int) -> BitArray
