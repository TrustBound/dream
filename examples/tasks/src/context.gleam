//// Application context - per-request data

/// Application context holds per-request mutable data
pub type TasksContext {
  /// The request identifier passed to task controllers.
  TasksContext(request_id: String)
}

/// Create new context for each request
///
/// ```gleam
/// import context.{new}
///
/// pub fn preview() {
///   new()
/// }
/// ```
pub fn new() -> TasksContext {
  TasksContext(request_id: "")
}
