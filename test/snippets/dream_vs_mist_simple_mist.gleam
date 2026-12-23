import gleam/bytes_tree.{from_string}
import gleam/erlang/process.{sleep_forever}
import gleam/http.{Get}
import gleam/http/request.{type Request}
import gleam/http/response.{type Response, set_body, set_header}
import gleam/io.{println, println_error}
import gleam/string.{inspect}
import mist.{type Connection, type ResponseData, Bytes, port, read_body, start}

pub fn handle_request(request: Request(Connection)) -> Response(ResponseData) {
  case read_body(request, max_body_limit: 1_000_000) {
    Ok(request_with_body) -> route_request(request_with_body)
    Error(reason) -> {
      println_error("Request failed. " <> inspect(reason))

      response.new(400)
      |> set_body(Bytes(bytes_tree.new()))
    }
  }
}

pub fn main() {
  let started =
    mist.new(handle_request)
    |> port(3000)
    |> start()

  case started {
    Ok(_server) -> sleep_forever()
    Error(reason) -> println("The server did not start. " <> inspect(reason))
  }
}

fn route_request(request: Request(BitArray)) -> Response(ResponseData) {
  case request.method, request.path {
    Get, "/" ->
      response.new(200)
      |> set_body(Bytes(from_string("Hello, World!")))
      |> set_header("content-type", "text/plain")
    _, _ ->
      response.new(404)
      |> set_body(Bytes(from_string("Not Found")))
  }
}
