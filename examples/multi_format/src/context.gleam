//// Application context for multi-format example

/// Application context holds per-request mutable data
pub type AppContext {
  /// Carry request-specific values through the middleware chain.
  AppContext(request_id: String)
}
