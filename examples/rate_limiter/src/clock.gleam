//// The time that the app reads. The running app reads the clock of the
//// computer. A test gives the app a fixed time, so that it can move time
//// forward without a sleep.

import gleam/time/timestamp.{type Timestamp, system_time}

/// The source of time used to determine when entries expire.
pub type Clock {
  /// The time of the computer
  SystemClock
  /// Always the same time. A test makes a new clock to move time forward.
  FixedClock(time: Timestamp)
}

/// The current time of `clock`
///
/// ```gleam
/// import clock.{read_time}
///
/// pub fn load_example(clock) {
///   read_time(clock)
/// }
/// ```
pub fn read_time(clock: Clock) -> Timestamp {
  case clock {
    SystemClock -> system_time()
    FixedClock(time:) -> time
  }
}
