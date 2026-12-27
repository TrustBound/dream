//// Requests to the app, sent through its router as the server sends
//// them, and the text of a response.

import dream/context.{EmptyContext}
import dream/dream.{route_request}
import dream/http/request.{Get, Http, Http1, Request}
import dream/http/response.{type Response, Bytes, File, Stream, Text, Upgrade}
import gleam/bit_array.{concat, to_string}
import gleam/option.{None}
import gleam/yielder.{to_list}
import router.{create_router}
import services.{type Services}

/// Sends `GET path` through the routes of the app, with `services`, and
/// gives the status and the whole body. A streamed body is read to its
/// end.
pub fn get(services: Services, path: String) -> #(Int, String) {
  let response =
    route_request(create_router(), get_request(path), EmptyContext, services)
  #(response.status, body_text(response))
}

fn body_text(response: Response) -> String {
  case response.body {
    File(_) -> "File on disk"
    Upgrade(_) -> "(an upgraded connection has no text body)"
    Text(text) -> text
    Bytes(bytes) -> bytes_text(bytes)
    Stream(chunks) -> chunks |> to_list |> concat |> bytes_text
  }
}

fn bytes_text(bytes: BitArray) -> String {
  case to_string(bytes) {
    Ok(text) -> text
    Error(Nil) -> "(the body is not UTF-8 text)"
  }
}

fn get_request(path: String) -> request.Request {
  Request(
    method: Get,
    protocol: Http,
    version: Http1,
    path:,
    query: "",
    params: [],
    host: None,
    port: None,
    remote_address: None,
    body: request.Text(""),
    headers: [],
    cookies: [],
    content_type: None,
    content_length: None,
  )
}
