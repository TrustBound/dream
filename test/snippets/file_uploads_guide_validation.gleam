import dream/context.{type AppContext}
import dream/http/api.{type Request, type Response, create_json_response}
import gleam/bit_array.{byte_size}
import gleam/json.{object, string, to_string}
import snippets/file_uploads_guide_file_type.{validate_file_type}
import snippets/file_uploads_guide_upload.{
  type FileData, type Services, invalid_upload_response, parse_multipart,
  save_file,
}

// Dream has no constants for these status codes
const payload_too_large = 413

const unsupported_media_type = 415

// 10MB
const max_file_size = 10_000_000

pub fn upload(
  request: Request,
  _context: AppContext,
  services: Services,
) -> Response {
  case parse_multipart(request) {
    Ok(file_data) -> validate_and_save(file_data, services.upload_directory)
    Error(reason) -> invalid_upload_response(reason, "file")
  }
}

fn validate_and_save(file_data: FileData, directory: String) -> Response {
  case validate_file_size(file_data.content) {
    Error(message) ->
      create_json_response(payload_too_large, error_json(message))
    Ok(_) -> check_file_type(file_data, directory)
  }
}

fn check_file_type(file_data: FileData, directory: String) -> Response {
  case validate_file_type(file_data.content_type) {
    Error(message) ->
      create_json_response(unsupported_media_type, error_json(message))
    Ok(_) -> save_file(file_data, directory)
  }
}

fn validate_file_size(content: BitArray) -> Result(Nil, String) {
  let size = byte_size(content)
  case size > max_file_size {
    True -> Error("File too large (max 10MB)")
    False -> Ok(Nil)
  }
}

fn error_json(message: String) -> String {
  object([#("error", string(message))])
  |> to_string()
}
