//// Test handler fixtures for router tests.

import dream/context.{type AppContext}
import dream/http/error.{get_error_message}
import dream/http/header.{Header}
import dream/http/params.{require_int}
import dream/http/request.{type Request, InvalidUtf8, MalformedBody, ReadFailed}
import dream/http/response.{
  type Response, type ResponseBody, Bytes, Response, Text,
}
import dream/router.{type EmptyServices}
import gleam/int.{to_string}
import gleam/option.{None, Some}

/// A generic test handler that returns a 200 response with "test" body.
pub fn test_handler(
  _request: Request,
  _context: AppContext,
  _services: EmptyServices,
) -> Response {
  Response(
    status: 200,
    body: Text("test"),
    headers: [Header("Content-Type", "text/plain; charset=utf-8")],
    cookies: [],
    content_type: Some("text/plain; charset=utf-8"),
  )
}

/// A handler that returns "literal" - used for testing literal route matches.
pub fn literal_handler(
  _request: Request,
  _context: AppContext,
  _services: EmptyServices,
) -> Response {
  Response(
    status: 200,
    body: Text("literal"),
    headers: [],
    cookies: [],
    content_type: None,
  )
}

/// A handler that returns "param" - used for testing parameter route matches.
pub fn param_handler(
  _request: Request,
  _context: AppContext,
  _services: EmptyServices,
) -> Response {
  Response(
    status: 200,
    body: Text("param"),
    headers: [],
    cookies: [],
    content_type: None,
  )
}

/// A handler that extracts :id param and returns it in the body.
/// Returns 400 if param is missing or invalid.
pub fn id_param_handler(
  request: Request,
  _context: AppContext,
  _services: EmptyServices,
) -> Response {
  case require_int(request, "id") {
    Ok(id) ->
      Response(
        status: 200,
        body: Text("id: " <> to_string(id)),
        headers: [],
        cookies: [],
        content_type: None,
      )
    Error(param_error) ->
      Response(
        status: 400,
        body: Text("Missing id parameter: " <> get_error_message(param_error)),
        headers: [],
        cookies: [],
        content_type: None,
      )
  }
}

/// A handler that extracts :user_id and :post_id params.
/// Returns 400 if either param is missing or invalid.
pub fn multi_param_handler(
  request: Request,
  _context: AppContext,
  _services: EmptyServices,
) -> Response {
  case require_int(request, "user_id"), require_int(request, "post_id") {
    Error(user_error), _ ->
      Response(
        status: 400,
        body: Text(
          "Missing user_id parameter: " <> get_error_message(user_error),
        ),
        headers: [],
        cookies: [],
        content_type: None,
      )
    Ok(_user_id), Error(post_error) ->
      Response(
        status: 400,
        body: Text(
          "Missing post_id parameter: " <> get_error_message(post_error),
        ),
        headers: [],
        cookies: [],
        content_type: None,
      )
    Ok(user_id), Ok(post_id) ->
      Response(
        status: 200,
        body: Text(
          "user: " <> to_string(user_id) <> ", post: " <> to_string(post_id),
        ),
        headers: [],
        cookies: [],
        content_type: None,
      )
  }
}

/// A handler that echoes the buffered body back.
pub fn echo_buffered_handler(
  request: Request,
  _context: AppContext,
  _services: EmptyServices,
) -> Response {
  case request.body {
    request.Text(text) -> plain_response(200, Text(text))
    request.Bytes(bytes) -> plain_response(200, Bytes(bytes))
    request.Stream(_chunks) ->
      plain_response(400, Text("Expected buffered body"))
  }
}

/// A handler that reads and echoes a streaming body.
pub fn echo_stream_handler(
  request: Request,
  _context: AppContext,
  _services: EmptyServices,
) -> Response {
  case request.body {
    request.Stream(_chunks) -> echo_body_as_text(request)
    request.Text(_text) -> plain_response(400, Text("Expected stream"))
    request.Bytes(_bytes) -> plain_response(400, Text("Expected stream"))
  }
}

fn echo_body_as_text(request: Request) -> Response {
  case request.get_body_as_string(request) {
    Ok(text) -> plain_response(200, Text(text))
    Error(InvalidUtf8) | Error(ReadFailed(MalformedBody)) ->
      plain_response(500, Text("Invalid UTF-8 or a broken stream"))
  }
}

fn plain_response(status: Int, body: ResponseBody) -> Response {
  Response(
    status: status,
    body: body,
    headers: [],
    cookies: [],
    content_type: None,
  )
}
