//// The JSON of the notes app

import gleam/json.{type Json, array, bool, int, object, string, to_string}
import notes/search_index.{type SearchPage}
import notes/store.{type Note}

/// A note that the app wrote. `indexed` is `False` when the store has the
/// change and the search index does not.
///
/// ```gleam
/// import notes/views.{format_written_note_json}
///
/// pub fn preview(note) {
///   format_written_note_json(note, True)
/// }
/// ```
pub fn format_written_note_json(note: Note, indexed: Bool) -> String {
  object([
    #("id", int(note.id)),
    #("title", string(note.title)),
    #("body", string(note.body)),
    #("indexed", bool(indexed)),
  ])
  |> to_string
}

/// A note that the app removed
///
/// ```gleam
/// import notes/views.{format_deleted_note_json}
///
/// pub fn preview(note) {
///   format_deleted_note_json(note, True)
/// }
/// ```
pub fn format_deleted_note_json(note: Note, indexed: Bool) -> String {
  object([#("id", int(note.id)), #("indexed", bool(indexed))])
  |> to_string
}

/// One page of search hits
///
/// ```gleam
/// import notes/views.{format_search_page_json}
///
/// pub fn preview(page) {
///   format_search_page_json(page)
/// }
/// ```
pub fn format_search_page_json(page: SearchPage) -> String {
  object([
    #("total", int(page.total)),
    #("page", int(page.paging.page)),
    #("size", int(page.paging.size)),
    #("notes", array(page.notes, note_json)),
  ])
  |> to_string
}

/// Encode the failure message for a JSON response.
///
/// ```gleam
/// import notes/views.{format_error_json}
///
/// pub fn preview() {
///   format_error_json("Item not found")
/// }
/// ```
pub fn format_error_json(message: String) -> String {
  object([#("error", string(message))])
  |> to_string
}

fn note_json(note: Note) -> Json {
  object([
    #("id", int(note.id)),
    #("title", string(note.title)),
    #("body", string(note.body)),
  ])
}
