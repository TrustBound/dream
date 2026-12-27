//// Task domain type

import gleam/option.{type Option}

/// A stored task including its current completion state.
pub type Task {
  /// Build a task from its persisted fields.
  Task(
    id: Int,
    title: String,
    description: Option(String),
    completed: Bool,
    priority: Int,
    due_date: Option(String),
    position: Int,
    project_id: Option(Int),
    created_at: String,
    updated_at: String,
  )
}

/// Editable task fields supplied when creating or updating a task.
pub type TaskData {
  /// Build the form input for a task.
  TaskData(
    title: String,
    description: Option(String),
    completed: Bool,
    priority: Int,
    due_date: Option(String),
    position: Int,
    project_id: Option(Int),
  )
}
