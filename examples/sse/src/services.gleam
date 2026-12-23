//// Dependencies shared across requests in the sse application.

import dream/services/broadcaster.{type Broadcaster, start_broadcaster}

/// A notification delivered to each open event stream.
pub type TickMessage {
  /// Advance the subscriber's counter by one interval.
  Tick
}

/// The request handlers share the tick broadcaster shared by event streams.
pub type Services {
  /// Provide the tick broadcaster shared by event streams to the controllers.
  Services(ticker: Broadcaster(TickMessage))
}

/// Prepare the shared dependencies used by the sse controllers.
///
/// ```gleam
/// import services.{initialize}
///
/// pub fn configure_application() {
///   initialize()
/// }
/// ```
pub fn initialize() -> Services {
  let assert Ok(ticker) = start_broadcaster()
  Services(ticker: ticker)
}
