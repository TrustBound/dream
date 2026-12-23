//// Data error types
////
//// Domain-specific error types for data operations.

/// The reason an application data operation could not complete.
pub type DataError {
  /// The requested record does not exist.
  NotFound
  /// A database operation failed before returning usable data.
  DatabaseError
  /// The supplied values did not meet the model requirements.
  InvalidData
}
