//// Counts each request of a client, and answers `429 Too Many Requests`
//// with a `Retry-After` header over the limit.

import clock.{read_time}
import dream/context.{type EmptyContext}
import dream/http/header.{add_header, get_header}
import dream/http/request.{type Request}
import dream/http/response.{type Response, Response, create_text_response}
import dream/http/status.{service_unavailable, too_many_requests}
import gleam/int.{to_string}
import gleam/option.{None, Some, unwrap}
import gleam/string.{split, trim}
import services.{type Services}
import services/rate_limiter_service.{
  Allowed, Denied, StoreFailed, count_request,
}

/// Count this request against the client budget before dispatch.
///
/// ```gleam
/// import middleware/rate_limit_middleware.{apply_rate_limit_middleware}
///
/// pub fn process_request(request, context, services, next) {
///   apply_rate_limit_middleware(request, context, services, next)
/// }
/// ```
pub fn apply_rate_limit_middleware(
  request: Request,
  context: EmptyContext,
  services: Services,
  next: fn(Request, EmptyContext, Services) -> Response,
) -> Response {
  let client = get_client_key(request)
  let now = read_time(services.clock)
  handle_limit(services, client, now, next, request, context)
}

fn handle_denial(limit: Int, retry_after_seconds: Int) -> Response {
  let response =
    create_text_response(
      too_many_requests,
      "Rate limit exceeded. Maximum "
        <> to_string(limit)
        <> " requests per minute.",
    )
    |> add_rate_limit_headers(limit, 0)
  Response(
    ..response,
    headers: add_header(
      response.headers,
      "Retry-After",
      to_string(retry_after_seconds),
    ),
  )
}

fn add_rate_limit_headers(
  response: Response,
  limit: Int,
  remaining: Int,
) -> Response {
  let headers =
    response.headers
    |> add_header("X-RateLimit-Limit", to_string(limit))
    |> add_header("X-RateLimit-Remaining", to_string(remaining))
  Response(..response, headers:)
}

/// The first address of `X-Forwarded-For`, or the address of the
/// connection. Trust `X-Forwarded-For` only behind your own proxy: a client
/// can send any value in it.
fn get_client_key(request: Request) -> String {
  case get_header(request.headers, "X-Forwarded-For") {
    Some(forwarded_for) -> get_first_address(forwarded_for)
    None -> unwrap(request.remote_address, "unknown")
  }
}

fn get_first_address(forwarded_for: String) -> String {
  case split(forwarded_for, ",") {
    [first, ..] -> trim(first)
    [] -> forwarded_for
  }
}

fn handle_limit(
  services: Services,
  client,
  now,
  next: fn(Request, EmptyContext, Services) -> Response,
  request: Request,
  context: EmptyContext,
) {
  case count_request(services.rate_limiter, client, now) {
    Ok(Allowed(limit:, remaining:)) ->
      next(request, context, services)
      |> add_rate_limit_headers(limit, remaining)
    Ok(Denied(limit:, retry_after_seconds:)) ->
      handle_denial(limit, retry_after_seconds)
    Error(StoreFailed(reason:)) ->
      create_text_response(
        service_unavailable,
        "The rate limit store failed: " <> reason,
      )
  }
}
