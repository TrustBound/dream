//// The search route: `GET /search?q=<text>&page=<page>&size=<size>`

import dream/context.{type EmptyContext}
import dream/http/request.{type Request, get_query_param}
import dream/http/response.{type Response, create_json_response}
import dream/http/status.{bad_request, ok}
import gleam/int.{parse, to_string}
import gleam/option.{None, Some}
import gleam/result.{try}
import notes/search_failure.{
  create_unexpected_answer_response, result_to_response,
}
import notes/search_index.{type Paging, Paging, SearchFailed, UnexpectedAnswer}
import notes/services.{type Services}
import notes/views.{format_error_json, format_search_page_json}

/// OpenSearch gives no hit past the first 10000 (the index setting
/// `max_result_window`), and answers 400 to a page past it
const last_hit = 10_000

/// Searches the titles and the bodies of the notes. `q` is required.
/// `page` starts at 1, and `size` is from 1 to 50, 10 when not given.
///
/// ```gleam
/// import notes/search_controller.{search}
///
/// pub fn handle_request(request, context, services) {
///   search(request, context, services)
/// }
/// ```
pub fn search(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case get_search(request.query) {
    Ok(#(text, paging)) -> find_notes(services, text, paging)
    Error(message) ->
      create_json_response(bad_request, format_error_json(message))
  }
}

fn find_notes(services: Services, text: String, paging: Paging) -> Response {
  case
    search_index.find_notes(services.index, text, paging, services.opensearch)
  {
    Ok(page) -> create_json_response(ok, format_search_page_json(page))
    Error(SearchFailed(error:)) -> result_to_response(error)
    Error(UnexpectedAnswer(reason:)) ->
      create_unexpected_answer_response(reason)
  }
}

fn get_search(query: String) -> Result(#(String, Paging), String) {
  use text <- try(get_text(query))
  use page <- try(get_number(query, "page", default: 1, highest: last_hit))
  use size <- try(get_number(query, "size", default: 10, highest: 50))
  case page * size <= last_hit {
    True -> Ok(#(text, Paging(page:, size:)))
    False -> Error("page times size must be 10000 or less")
  }
}

fn get_text(query: String) -> Result(String, String) {
  case get_query_param(query, "q") {
    Some("") | None -> Error("Give the search text in q")
    Some(text) -> Ok(text)
  }
}

fn get_number(
  query: String,
  name: String,
  default default: Int,
  highest highest: Int,
) -> Result(Int, String) {
  case get_query_param(query, name) {
    None -> Ok(default)
    Some(text) -> parse_number(text, name, highest)
  }
}

fn parse_number(
  text: String,
  name: String,
  highest: Int,
) -> Result(Int, String) {
  case parse(text) {
    Ok(number) if number >= 1 && number <= highest -> Ok(number)
    Ok(_number) | Error(Nil) ->
      Error(name <> " must be a number from 1 to " <> to_string(highest))
  }
}
