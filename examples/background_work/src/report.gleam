//// The work of a job in this example: a short summary of a text. In your
//// app, this is the slow work, such as a PDF or a large export.

import gleam/int.{to_string}
import gleam/list.{filter, flat_map, length}
import gleam/string.{split}

/// The number of words and lines in `text`
///
/// ```gleam
/// import report.{summarise}
///
/// pub fn preview() {
///   summarise("Hello")
/// }
/// ```
pub fn summarise(text: String) -> String {
  let lines = split(text, "\n")
  let words =
    lines
    |> flat_map(split(_, " "))
    |> filter(fn(word) { word != "" })
  "words: "
  <> to_string(length(words))
  <> ", lines: "
  <> to_string(length(lines))
}
