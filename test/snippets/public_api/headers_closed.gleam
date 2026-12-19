//// Public API rule 9: the step of the parser is private. A test calls
//// parse_headers and checks what comes back.

import gleam/list.{filter_map}
import gleam/string.{split, split_once}

pub fn parse_headers(text: String) -> List(#(String, String)) {
  text
  |> split(on: "\n")
  |> filter_map(split_header)
}

fn split_header(line: String) -> Result(#(String, String), Nil) {
  split_once(line, on: ":")
}
