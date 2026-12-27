//// Public API rule 9, the counterexample: a step of the parser is public,
//// so that a test can reach it.

import gleam/list.{filter_map}
import gleam/string.{split, split_once}

pub fn parse_headers(text: String) -> List(#(String, String)) {
  text
  |> split(on: "\n")
  |> filter_map(split_header)
}

/// Public only so that a test can call it.
pub fn split_header(line: String) -> Result(#(String, String), Nil) {
  split_once(line, on: ":")
}
