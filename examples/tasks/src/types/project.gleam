//// Project domain type

import gleam/option.{type Option}

/// A stored project with its identity and description.
pub type Project {
  /// Build a project from its persisted fields.
  Project(
    id: Int,
    name: String,
    description: Option(String),
    color: Option(String),
    created_at: String,
  )
}

/// Editable project fields supplied by the form.
pub type ProjectData {
  /// Build the form input for a project.
  ProjectData(name: String, description: Option(String), color: Option(String))
}
