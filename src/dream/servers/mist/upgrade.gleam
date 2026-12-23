//// The transport contract of a deferred protocol upgrade.

import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import mist.{type Connection, type ResponseData}

/// The handler supplies the live connection and final response headers
/// once middleware accepts the upgrade. Controllers use the WebSocket
/// and SSE helpers to build this callback without touching the socket.
pub type Upgrade =
  fn(Request(Connection), List(#(String, String))) -> Response(ResponseData)
