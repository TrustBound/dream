//// The controllers that write notes. Each one writes the store first, then
//// the search index. A failed index write does not fail the request: the
//// answer says `"indexed": false`, and a reindex task fixes the index.

import dream/context.{type EmptyContext}
import dream/http/error.{error_to_status_code, get_error_message} as http_error
import dream/http/params.{require_int, require_json}
import dream/http/request.{type Request}
import dream/http/response.{type Response, create_json_response}
import dream/http/status.{created, internal_server_error, not_found, ok}
import dream_opensearch/client.{type OpenSearchError, describe_error}
import gleam/dynamic/decode.{type Decoder, field, string, success}
import gleam/int.{to_string}
import gleam/io.{println_error}
import gleam/result.{map, try}
import notes/search_index.{remove_note}
import notes/services.{type Services}
import notes/store.{
  type Draft, type Note, type StoreError, Draft, NoteNotFound, StoreDidNotAnswer,
}
import notes/views.{
  format_deleted_note_json, format_error_json, format_written_note_json,
}

/// `POST /notes`: keeps the note, then indexes it
///
/// ```gleam
/// import notes/notes_controller.{create}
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
  case require_json(request, draft_decoder()) {
    Ok(draft) -> create_note(services, draft)
    Error(error) -> create_bad_request(error)
  }
}

/// `PUT /notes/:id`: changes the note, then indexes it again
///
/// ```gleam
/// import notes/notes_controller.{update}
///
/// pub fn handle_request(request, context, services) {
///   update(request, context, services)
/// }
/// ```
pub fn update(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  let draft = {
    use id <- try(require_int(request, "id"))
    use draft <- map(require_json(request, draft_decoder()))
    #(id, draft)
  }
  case draft {
    Ok(#(id, draft)) -> set_note(services, id, draft)
    Error(error) -> create_bad_request(error)
  }
}

/// `DELETE /notes/:id`: removes the note, then removes it from the index
///
/// ```gleam
/// import notes/notes_controller.{delete}
///
/// pub fn handle_request(request, context, services) {
///   delete(request, context, services)
/// }
/// ```
pub fn delete(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case require_int(request, "id") {
    Ok(id) -> delete_note(services, id)
    Error(error) -> create_bad_request(error)
  }
}

fn create_note(services: Services, draft: Draft) -> Response {
  case store.create(services.notes, draft) {
    Ok(note) ->
      create_json_response(
        created,
        format_written_note_json(note, store_note(services, note)),
      )
    Error(error) -> store_failure(error)
  }
}

fn set_note(services: Services, id: Int, draft: Draft) -> Response {
  case store.update(services.notes, id, draft) {
    Ok(note) ->
      create_json_response(
        ok,
        format_written_note_json(note, store_note(services, note)),
      )
    Error(error) -> store_failure(error)
  }
}

fn delete_note(services: Services, id: Int) -> Response {
  case store.delete(services.notes, id) {
    Ok(note) ->
      remove_note(services.index, note.id, services.opensearch)
      |> is_indexed
      |> format_deleted_note_json(note, _)
      |> create_json_response(ok, _)
    Error(error) -> store_failure(error)
  }
}

/// `True` when the index has the note. The store has it either way.
fn store_note(services: Services, note: Note) -> Bool {
  search_index.store_note(services.index, note, services.opensearch)
  |> is_indexed
}

fn is_indexed(written: Result(Nil, OpenSearchError)) -> Bool {
  case written {
    Ok(Nil) -> True
    Error(error) -> {
      println_error(
        "The index missed a change, reindex: " <> describe_error(error),
      )
      False
    }
  }
}

fn store_failure(error: StoreError) -> Response {
  case error {
    NoteNotFound(id:) ->
      create_json_response(
        not_found,
        format_error_json("No note " <> to_string(id)),
      )
    StoreDidNotAnswer ->
      create_json_response(
        internal_server_error,
        format_error_json("The note store did not answer."),
      )
  }
}

fn create_bad_request(error: http_error.Error) -> Response {
  create_json_response(
    error_to_status_code(error),
    format_error_json(get_error_message(error)),
  )
}

fn draft_decoder() -> Decoder(Draft) {
  use title <- field("title", string)
  use body <- field("body", string)
  success(Draft(title:, body:))
}
