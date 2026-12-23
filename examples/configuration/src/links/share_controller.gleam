//// The controller of `GET /items/:id/share`.

import dream/context.{type EmptyContext}
import dream/http/api.{type Request, type Response, require_string}
import dream/http/error.{get_error_message}
import dream/http/response.{create_text_response}
import dream/http/status.{bad_request, ok}
import gleam/option.{Some}
import gleam/uri.{Uri, to_string}
import links/services.{type Services}
import links/signing_key.{sign}

/// Answers with a signed link to the item. The site URL and the key come
/// from the services, not from the environment.
///
/// ```gleam
/// import links/share_controller.{share}
///
/// pub fn handle_request(request, context, services) {
///   share(request, context, services)
/// }
/// ```
pub fn share(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case require_string(request, "id") {
    Ok(id) -> create_text_response(ok, create_share_link(services, id))
    Error(param_error) ->
      create_text_response(bad_request, get_error_message(param_error))
  }
}

fn create_share_link(services: Services, id: String) -> String {
  let path = "/items/" <> id
  let signature = sign(services.signing_key, path)
  Uri(..services.site_url, path:, query: Some("signature=" <> signature))
  |> to_string
}
