import dream/context.{type AppContext}
import dream/http/api.{
  type Request, type Response, create_json_response, created,
  internal_server_error,
}
import gleam/io.{println_error}
import gleam/json.{array, object, string, to_string}
import gleam/list.{map}
import gleam/result.{all, replace}
import simplifile.{type FileError, describe_error, write_bits}
import snippets/file_uploads_guide_upload.{
  type FileData, type Services, generate_filename, invalid_upload_response,
  parse_multipart_files,
}

pub fn upload_multiple(
  request: Request,
  _context: AppContext,
  services: Services,
) -> Response {
  case parse_multipart_files(request) {
    Ok(files) -> save_all_files(files, services.upload_directory)
    Error(reason) -> invalid_upload_response(reason, "files")
  }
}

fn save_all_files(files: List(FileData), directory: String) -> Response {
  let results = map(files, save_file_result(_, directory))

  case all(results) {
    Ok(filenames) -> create_json_response(created, filenames_json(filenames))
    Error(reason) -> {
      println_error("Cannot save multipart upload. " <> describe_error(reason))

      create_json_response(
        internal_server_error,
        "{\"error\": \"Some files failed\"}",
      )
    }
  }
}

fn filenames_json(filenames: List(String)) -> String {
  object([#("filenames", array(filenames, string))])
  |> to_string()
}

fn save_to_disk(path: String, content: BitArray) -> Result(String, FileError) {
  write_bits(path, content)
  |> replace(path)
}

fn save_file_result(
  file_data: FileData,
  directory: String,
) -> Result(String, FileError) {
  let filename = generate_filename(file_data.original_name)
  save_to_disk(directory <> "/" <> filename, file_data.content)
  |> replace(filename)
}
