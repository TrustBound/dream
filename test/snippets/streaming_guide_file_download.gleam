//// Streaming guide: Large File Streaming
////
//// A controller that sends a file from disk in 64 KB chunks, as shown in
//// docs/guides/streaming.md.

import dream/http/request.{type Request}
import dream/http/response.{
  type Response, create_empty_response, create_stream_response,
}
import dream/http/status.{not_found, ok}
import gleam/result.{map, unwrap}
import gleam/yielder.{type Step, type Yielder, Done, Next, unfold}
import simplifile.{read_bits}

pub type Services {
  Services(file_path: String)
}

pub fn download_file(
  _request: Request,
  _context,
  services: Services,
) -> Response {
  read_bits(services.file_path)
  |> map(create_file_stream)
  |> map(create_binary_stream_response)
  |> unwrap(create_empty_response(not_found))
}

fn create_file_stream(file_data: BitArray) -> Yielder(BitArray) {
  unfold(file_data, take_next_chunk)
}

fn take_next_chunk(remaining: BitArray) -> Step(BitArray, BitArray) {
  case remaining {
    <<>> -> Done
    <<chunk:bytes-size(65_536), rest:bytes>> -> Next(chunk, rest)
    last_chunk -> Next(last_chunk, <<>>)
  }
}

fn create_binary_stream_response(stream: Yielder(BitArray)) -> Response {
  create_stream_response(ok, stream, "application/octet-stream")
}
