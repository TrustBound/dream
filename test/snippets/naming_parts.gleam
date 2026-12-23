//// Naming: `omit_{noun}` gives a value without the parts that match a
//// test, `trim_{noun}` cuts a known piece off the start or the end,
//// `split_{noun}` cuts a value into its parts, and `join_{noun}` puts path
//// parts into one path.

import dream/http/api.{type Header}
import gleam/list.{filter}
import gleam/string.{drop_end, ends_with, join, lowercase, split, starts_with}

pub fn omit_internal_headers(headers: List(Header)) -> List(Header) {
  filter(headers, is_public_header)
}

pub fn trim_trailing_slash(path: String) -> String {
  case has_trailing_slash(path) {
    True -> drop_end(path, 1)
    False -> path
  }
}

pub fn split_path(path: String) -> List(String) {
  split(path, "/")
  |> filter(is_segment)
}

pub fn join_path(segments: List(String)) -> String {
  "/" <> join(segments, "/")
}

fn is_public_header(header: Header) -> Bool {
  !starts_with(lowercase(header.name), "x-internal-")
}

fn is_segment(part: String) -> Bool {
  part != ""
}

fn has_trailing_slash(path: String) -> Bool {
  path != "/" && ends_with(path, "/")
}
