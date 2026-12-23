//// Context Helpers
////
//// Helper functions for working with database context

import context.{type DatabaseContext}

/// Update context with a new request_id
///
/// ```gleam
/// import context_helpers.{update_request_id}
///
/// pub fn change_example(context) {
///   update_request_id(context, "req-17")
/// }
/// ```
pub fn update_request_id(
  _context: DatabaseContext,
  request_id: String,
) -> DatabaseContext {
  context.DatabaseContext(request_id: request_id)
}
