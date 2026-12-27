//// Architecture reference: a view
////
//// Pure functions that format a task as JSON or as HTML.

import gleam/json.{bool, int, object, to_string}
import gleam/string.{replace}
import snippets/architecture_task.{type Task}

pub fn to_json(task: Task) -> String {
  object([
    #("id", int(task.id)),
    #("title", json.string(task.title)),
    #("completed", bool(task.completed)),
  ])
  |> to_string()
}

pub fn to_html(task: Task) -> String {
  "<li class=\"task\">" <> escape_html(task.title) <> "</li>"
}

fn escape_html(text: String) -> String {
  text
  |> replace("&", "&amp;")
  |> replace("<", "&lt;")
  |> replace(">", "&gt;")
  |> replace("\"", "&quot;")
}
