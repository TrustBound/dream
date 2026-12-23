//// The search index of the notes in OpenSearch: a copy of the store that
//// OpenSearch can search. Each function takes the client and the index
//// name from the services.

import dream_opensearch/client.{
  type Client, type OpenSearchError, Rejected, send_request,
}
import dream_opensearch/document.{create_index, delete, search}
import gleam/dynamic/decode.{type Decoder, at, field, list, subfield, success}
import gleam/http.{Head}
import gleam/int
import gleam/json.{array, object, parse, preprocessed_array}
import gleam/result.{map, map_error, replace, try}
import gleam/string.{inspect}
import notes/store.{type Note, Note}

/// Which page of the hits to give, and how many hits are on a page
pub type Paging {
  /// The slice of matching notes requested by a caller.
  Paging(page: Int, size: Int)
}

/// One page of the notes that match a search
pub type SearchPage {
  /// A page of search hits and information about the other results.
  SearchPage(total: Int, paging: Paging, notes: List(Note))
}

/// A search request, index operation or decoding failure.
pub type SearchError {
  /// The request to OpenSearch failed
  SearchFailed(error: OpenSearchError)
  /// OpenSearch answered, but the answer is not the search result we expect
  UnexpectedAnswer(reason: String)
}

/// Creates the index with its mapping when it does not exist. The app
/// calls it one time, at start.
///
/// ```gleam
/// import notes/search_index.{require_index}
///
/// pub fn preview(opensearch) {
///   require_index("notes", opensearch)
/// }
/// ```
pub fn require_index(
  index: String,
  opensearch: Client,
) -> Result(Nil, OpenSearchError) {
  case send_request(opensearch, Head, "/" <> index, "") {
    Ok(_body) -> Ok(Nil)
    Error(Rejected(status: 404, ..)) ->
      create_index(opensearch, index, mapping())
      |> replace(Nil)
    Error(error) -> Error(error)
  }
}

/// Puts `note` in the index, or replaces the copy that is there
///
/// ```gleam
/// import notes/search_index.{store_note}
///
/// pub fn preview(note, opensearch) {
///   store_note("notes", note, opensearch)
/// }
/// ```
pub fn store_note(
  index: String,
  note: Note,
  opensearch: Client,
) -> Result(Nil, OpenSearchError) {
  document.index(
    opensearch,
    index,
    int.to_string(note.id),
    format_note_json(note),
  )
  |> replace(Nil)
}

/// Removes the note with `id` from the index. A note that is not in the
/// index is not an error: it was written while search was down.
///
/// ```gleam
/// import notes/search_index.{remove_note}
///
/// pub fn change_example(opensearch) {
///   remove_note("notes", 7, opensearch)
/// }
/// ```
pub fn remove_note(
  index: String,
  id: Int,
  opensearch: Client,
) -> Result(Nil, OpenSearchError) {
  case delete(opensearch, index, int.to_string(id)) {
    Ok(_body) -> Ok(Nil)
    Error(Rejected(status: 404, ..)) -> Ok(Nil)
    Error(error) -> Error(error)
  }
}

/// The notes whose title or body match `text`, best match first
///
/// ```gleam
/// import notes/search_index.{find_notes}
///
/// pub fn load_example(paging, opensearch) {
///   find_notes("notes", "Hello", paging, opensearch)
/// }
/// ```
pub fn find_notes(
  index: String,
  text: String,
  paging: Paging,
  opensearch: Client,
) -> Result(SearchPage, SearchError) {
  use answer <- try(
    search(opensearch, index, build_search_query(text, paging))
    |> map_error(SearchFailed),
  )
  parse(answer, hits_decoder())
  |> map(fn(hits) { SearchPage(total: hits.0, paging:, notes: hits.1) })
  |> map_error(fn(error) { UnexpectedAnswer(inspect(error)) })
}

/// One shard keeps the scores the same from run to run in a small index.
/// No replicas, because the development cluster has one node: a cluster
/// with more nodes sets replicas.
fn mapping() -> String {
  object([
    #(
      "settings",
      object([
        #("number_of_shards", json.int(1)),
        #("number_of_replicas", json.int(0)),
      ]),
    ),
    #(
      "mappings",
      object([
        #(
          "properties",
          object([
            #("id", object([#("type", json.string("integer"))])),
            #("title", object([#("type", json.string("text"))])),
            #("body", object([#("type", json.string("text"))])),
          ]),
        ),
      ]),
    ),
  ])
  |> json.to_string
}

/// A title match counts twice as much as a body match. The ID breaks a
/// tie, so a page has the same notes each time.
fn build_search_query(text: String, paging: Paging) -> String {
  object([
    #("from", json.int({ paging.page - 1 } * paging.size)),
    #("size", json.int(paging.size)),
    #(
      "query",
      object([
        #(
          "multi_match",
          object([
            #("query", json.string(text)),
            #("fields", array(["title^2", "body"], json.string)),
          ]),
        ),
      ]),
    ),
    #(
      "sort",
      preprocessed_array([
        json.string("_score"),
        object([#("id", json.string("asc"))]),
      ]),
    ),
  ])
  |> json.to_string
}

fn format_note_json(note: Note) -> String {
  object([
    #("id", json.int(note.id)),
    #("title", json.string(note.title)),
    #("body", json.string(note.body)),
  ])
  |> json.to_string
}

fn hits_decoder() -> Decoder(#(Int, List(Note))) {
  use total <- subfield(["hits", "total", "value"], decode.int)
  use notes <- subfield(["hits", "hits"], list(at(["_source"], note_decoder())))
  success(#(total, notes))
}

fn note_decoder() -> Decoder(Note) {
  use id <- field("id", decode.int)
  use title <- field("title", decode.string)
  use body <- field("body", decode.string)
  success(Note(id:, title:, body:))
}
