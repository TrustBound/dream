import dream/http/header.{Header}
import dream/http/response.{type Response, Response, Text, create_json_response}
import dream/http/status.{ok}
import gleam/option.{Some}

// Using builder (recommended)
pub fn with_builder(user_json: String) -> Response {
  create_json_response(ok, user_json)
}

// Constructing directly (not recommended)
pub fn by_hand(user_json: String) -> Response {
  Response(
    status: 200,
    body: Text(user_json),
    headers: [Header("Content-Type", "application/json; charset=utf-8")],
    cookies: [],
    content_type: Some("application/json; charset=utf-8"),
  )
}
