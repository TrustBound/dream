//// BEAM guide: measure a duration with monotonic time

import gleam/time/duration.{to_milliseconds}
import gleam/time/timestamp.{difference, system_time}

type TimeUnit {
  Millisecond
}

/// Wrong: system time is the time of day, and the runtime moves it when
/// the clock of the machine changes, also backwards. A duration from it
/// can be too long, too short or below zero.
pub fn milliseconds_by_clock(work: fn() -> a) -> Int {
  let start = system_time()
  let _ = work()
  difference(start, system_time())
  |> to_milliseconds
}

/// Fix: monotonic time never goes back, so use it for durations
pub fn milliseconds(work: fn() -> a) -> Int {
  let start = monotonic_time(Millisecond)
  let _ = work()
  monotonic_time(Millisecond) - start
}

/// The current monotonic time in milliseconds
pub fn now() -> Int {
  monotonic_time(Millisecond)
}

@external(erlang, "erlang", "monotonic_time")
fn monotonic_time(unit: TimeUnit) -> Int
