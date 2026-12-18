//// Naming: `omit_{noun}` gives a value without the parts that match a
//// test, `trim_{noun}` cuts a known piece off the start or the end,
//// `split_{noun}` cuts a value into its parts, and `join_{noun}` puts path
//// parts into one path.

import dream/http.{type Header}
import gleam/list.{filter}
import gleam/string

pub fn omit_internal_headers(headers: List(Header)) -> List(Header) {
  filter(headers, is_public_header)
}

pub fn trim_trailing_slash(path: String) -> String {
  case path != "/" && string.ends_with(path, "/") {
    True -> string.drop_end(path, 1)
    False -> path
  }
}

pub fn split_path(path: String) -> List(String) {
  string.split(path, "/")
  |> filter(is_segment)
}

pub fn join_path(segments: List(String)) -> String {
  "/" <> string.join(segments, "/")
}

fn is_public_header(header: Header) -> Bool {
  !string.starts_with(string.lowercase(header.name), "x-internal-")
}

fn is_segment(part: String) -> Bool {
  part != ""
}
