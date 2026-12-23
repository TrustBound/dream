//// Contracts for routes and controllers use a complete HTTP/1 request.

import dream/http/request.{type Method, type Request, Http, Http1, Request, Text}
import gleam/option.{None}

pub fn make_request(method: Method, path: String) -> Request {
  Request(
    method: method,
    protocol: Http,
    version: Http1,
    path: path,
    query: "",
    params: [],
    host: None,
    port: None,
    remote_address: None,
    body: Text(""),
    headers: [],
    cookies: [],
    content_type: None,
    content_length: None,
  )
}
