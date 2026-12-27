//// The routes of the lists app. Each controller takes the connection from
//// services, and gives it to the model.

import dream/context.{type EmptyContext}
import dream/http/api.{type Request, type Response, require_int, require_json}
import dream/http/error.{get_error_message}
import dream/http/response.{create_json_response}
import dream/http/status.{
  created, internal_server_error, not_found, ok, unprocessable_content,
}
import gleam/dynamic/decode.{type Decoder, field, list, success}
import gleam/int
import gleam/json.{array, object}
import lists/list_model.{
  type ListError, type ShoppingList, ItemTooLong, NoSuchList, QueryFailed, all,
  create_share_token, get,
}
import lists/services.{type Services}

/// GET /lists: the id and the name of each list.
///
/// ```gleam
/// import lists/lists_controller.{index}
///
/// pub fn handle_request(request, context, services) {
///   index(request, context, services)
/// }
/// ```
pub fn index(
  _request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case all(services.database) {
    Ok(lists) ->
      create_json_response(
        ok,
        array(lists, fn(pair) {
          object([
            #("id", json.int(pair.0)),
            #("name", json.string(pair.1)),
          ])
        })
          |> json.to_string,
      )
    Error(list_error) -> error_response(list_error)
  }
}

/// POST /lists: creates a list and its items, from
/// `{"name": "...", "items": ["...", ...]}`.
///
/// ```gleam
/// import lists/lists_controller.{create}
///
/// pub fn handle_request(request, context, services) {
///   create(request, context, services)
/// }
/// ```
pub fn create(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case require_json(request, new_list_decoder()) {
    Error(request_error) -> bad_request(request_error)
    Ok(#(name, items)) -> create_list_response(name, items, services)
  }
}

/// GET /lists/:id: a list and its items.
///
/// ```gleam
/// import lists/lists_controller.{show}
///
/// pub fn handle_request(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case require_int(request, "id") {
    Error(request_error) -> bad_request(request_error)
    Ok(id) -> get_list_response(id, services)
  }
}

/// GET /lists/:id/share: the link that shares a list.
///
/// ```gleam
/// import lists/lists_controller.{share}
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
  case require_int(request, "id") {
    Error(request_error) -> bad_request(request_error)
    Ok(id) -> create_share_response(id, services)
  }
}

fn new_list_decoder() -> Decoder(#(String, List(String))) {
  use name <- field("name", decode.string)
  use items <- field("items", list(decode.string))
  success(#(name, items))
}

fn find_json(shopping_list: ShoppingList) -> String {
  object([
    #("id", json.int(shopping_list.id)),
    #("name", json.string(shopping_list.name)),
    #("items", array(shopping_list.items, json.string)),
  ])
  |> json.to_string
}

// The cause of a failed query stays in the server: the client gets a 500
// with no SQL in it
fn error_response(list_error: ListError) -> Response {
  case list_error {
    NoSuchList(id:) ->
      create_json_response(
        not_found,
        format_error_json("No list " <> int.to_string(id)),
      )
    ItemTooLong ->
      create_json_response(
        unprocessable_content,
        format_error_json("Each item needs 1 to 40 characters"),
      )
    QueryFailed(_) ->
      create_json_response(
        internal_server_error,
        format_error_json("Database error"),
      )
  }
}

fn bad_request(request_error: error.Error) -> Response {
  create_json_response(
    status.bad_request,
    format_error_json(get_error_message(request_error)),
  )
}

fn format_error_json(message: String) -> String {
  object([#("error", json.string(message))]) |> json.to_string
}

fn create_list_response(name, items, services: Services) {
  case list_model.create(name, items, services.database) {
    Ok(shopping_list) -> create_json_response(created, find_json(shopping_list))
    Error(list_error) -> error_response(list_error)
  }
}

fn get_list_response(id, services: Services) {
  case get(id, services.database) {
    Ok(shopping_list) -> create_json_response(ok, find_json(shopping_list))
    Error(list_error) -> error_response(list_error)
  }
}

fn create_share_response(id, services: Services) {
  case create_share_token(id, services.database) {
    Ok(token) ->
      create_json_response(
        ok,
        object([#("url", json.string("/shared/" <> token))])
          |> json.to_string,
      )
    Error(list_error) -> error_response(list_error)
  }
}
