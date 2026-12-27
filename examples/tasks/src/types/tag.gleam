//// Tag domain type

import gleam/option.{type Option}

/// A label that can be attached to a task.
pub type Tag {
  /// Build a tag from its persisted fields.
  Tag(id: Int, name: String, color: Option(String))
}

/// Editable tag fields before the database assigns an identifier.
pub type TagData {
  /// Build the form input for a tag.
  TagData(name: String, color: Option(String))
}
