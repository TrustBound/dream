import dream/http/response.{type ResponseBody, Bytes, File, Stream, Text}
import gleam/json.{type Json, to_string}
import gleam/yielder.{type Yielder}

pub fn response_bodies(
  data: Json,
  image_data: BitArray,
  file_chunks: Yielder(BitArray),
) -> List(ResponseBody) {
  [
    // Text responses (most common)
    Text("Hello, World!"),
    Text(to_string(data)),
    // Binary response
    Bytes(image_data),
    File("public/sample.pdf"),
    // Streaming response
    Stream(file_chunks),
  ]
}
