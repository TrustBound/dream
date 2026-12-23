//// Multiple formats guide: one view module, three presentations

import gleam/json.{int, object, string, to_string}
import snippets/templates_guide_components.{task_card}
import snippets/templates_guide_layouts.{build_page}
import snippets/templates_guide_task.{type Task}

// JSON representation
pub fn to_json(task: Task) -> String {
  object([
    #("id", int(task.id)),
    #("title", string(task.title)),
  ])
  |> to_string()
}

// HTML Partial (for HTMX or including in other pages)
pub fn card(task: Task) -> String {
  // Components compose elements into reusable pieces
  task_card(task)
}

// Full HTML Page
pub fn page(task: Task) -> String {
  // Layouts wrap components with consistent structure
  build_page(task.title, card(task))
}
