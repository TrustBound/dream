//// BEAM guide: build a string with string_tree

import gleam/list.{fold}
import gleam/string_tree.{append, new, to_string}

/// Wrong: puts each line in front of the text so far. Each step copies
/// all of the text so far.
pub fn report_by_prepending(lines: List(String)) -> String {
  fold(lines, "", fn(text, line) { line <> "\n" <> text })
}

/// Adds each line to the end of the text so far. The runtime can grow
/// the text in place when nothing else holds the old text.
pub fn report_by_appending(lines: List(String)) -> String {
  fold(lines, "", fn(text, line) { text <> line <> "\n" })
}

/// Fix: collect the pieces in a string tree, and join them one time at
/// the end
pub fn report(lines: List(String)) -> String {
  fold(lines, new(), fn(tree, line) {
    tree
    |> append(line)
    |> append("\n")
  })
  |> to_string
}
