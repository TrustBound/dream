//// A fixed-window rate limit for each client, in two dream_ets tables.
//// The first request of a client starts its windows, and each window lasts
//// `window_seconds`. Each request adds one to the count of its window in
//// one atomic ETS step.

import dream_ets/config
import dream_ets/helpers.{increment}
import dream_ets/operations.{add_if_absent, delete, get, get_pairs, member}
import dream_ets/table.{type EtsError, type Table}
import gleam/int.{parse, to_string}
import gleam/list.{filter, length, try_each}
import gleam/option.{None, Some}
import gleam/result.{map_error, replace, try}
import gleam/string.{inspect, split_once}
import gleam/time/timestamp.{type Timestamp, to_unix_seconds_and_nanoseconds}

/// The number of requests allowed in each time window.
pub type RateLimitConfig {
  /// Build a request budget and its reset interval.
  RateLimitConfig(max_requests: Int, window_seconds: Int)
}

/// What the rate limit says about one request
pub type Decision {
  /// The request can go on. `remaining` more requests fit in the window.
  Allowed(limit: Int, remaining: Int)
  /// The client sent too many requests. The window ends in
  /// `retry_after_seconds`.
  Denied(limit: Int, retry_after_seconds: Int)
}

/// Why the limiter could not accept a request.
pub type RateLimitError {
  /// An ETS operation failed, for example because the table is gone
  StoreFailed(reason: String)
}

/// The shared state used to count requests for each client.
pub opaque type RateLimiter {
  RateLimiter(
    /// The time of the first request of each client, in milliseconds
    starts: Table(String, Int),
    /// The count of each window, under "<window start> <client>"
    counts: Table(String, Int),
    config: RateLimitConfig,
  )
}

/// 10 requests in each 60 seconds
///
/// ```gleam
/// import services/rate_limiter_service.{default_config}
///
/// pub fn preview() {
///   default_config()
/// }
/// ```
pub fn default_config() -> RateLimitConfig {
  RateLimitConfig(max_requests: 10, window_seconds: 60)
}

/// Makes the two tables. The process that calls this function owns them:
/// call it in a process that lives as long as the app.
///
/// ```gleam
/// import services/rate_limiter_service.{new}
///
/// pub fn preview(config) {
///   new("Alex", config)
/// }
/// ```
pub fn new(
  name: String,
  config: RateLimitConfig,
) -> Result(RateLimiter, EtsError) {
  use starts <- try(
    config.new(name <> "_starts")
    |> config.counter()
    |> config.set_write_concurrency(True)
    |> config.create(),
  )
  use counts <- result.map(
    config.new(name <> "_counts")
    |> config.counter()
    |> config.set_write_concurrency(True)
    |> config.create(),
  )
  RateLimiter(starts:, counts:, config:)
}

/// Counts one request of `client` at `now`, and says if it can go on
///
/// ```gleam
/// import services/rate_limiter_service.{count_request}
///
/// pub fn preview(limiter, now) {
///   count_request(limiter, "reader-7", now)
/// }
/// ```
pub fn count_request(
  limiter: RateLimiter,
  client: String,
  now: Timestamp,
) -> Result(Decision, RateLimitError) {
  let now_milliseconds = duration_to_milliseconds(now)
  use first_start <- try(find_first_start(limiter, client, now_milliseconds))
  let window_start = find_window_start(limiter, first_start, now_milliseconds)
  use count <- result.map(
    increment(limiter.counts, count_key(window_start, client))
    |> map_error(store_failed),
  )
  decide(limiter, count, window_start, now_milliseconds)
}

/// Deletes the counts of the windows that ended before `now`, and the start
/// of each client with no request in its current window. Gives the number
/// of rows that it deleted. Without it, the tables keep rows for each
/// client that ever sent a request.
///
/// ```gleam
/// import services/rate_limiter_service.{sweep}
///
/// pub fn preview(limiter, now) {
///   sweep(limiter, now)
/// }
/// ```
pub fn sweep(
  limiter: RateLimiter,
  now: Timestamp,
) -> Result(Int, RateLimitError) {
  let now_milliseconds = duration_to_milliseconds(now)
  use counts <- try(remove_expired_counts(limiter, now_milliseconds))
  use starts <- result.map(remove_expired_starts(limiter, now_milliseconds))
  counts + starts
}

/// The time of the first request of `client`. `insert_new` is atomic: when
/// two first requests come at the same time, one start wins, and both use
/// it.
fn find_first_start(
  limiter: RateLimiter,
  client: String,
  now_milliseconds: Int,
) -> Result(Int, RateLimitError) {
  case add_if_absent(limiter.starts, client, now_milliseconds) {
    Ok(True) -> Ok(now_milliseconds)
    Ok(False) -> get_first_start(limiter, client, now_milliseconds)
    Error(error) -> Error(store_failed(error))
  }
}

fn get_first_start(
  limiter: RateLimiter,
  client: String,
  now_milliseconds: Int,
) -> Result(Int, RateLimitError) {
  case get(limiter.starts, client) {
    Ok(Some(first_start)) -> Ok(first_start)
    // The sweep deleted the row after `insert_new` saw it: start again
    Ok(None) -> find_first_start(limiter, client, now_milliseconds)
    Error(error) -> Error(store_failed(error))
  }
}

/// The start of the window that holds `now`. The windows of a client follow
/// each other from its first request.
fn find_window_start(
  limiter: RateLimiter,
  first_start: Int,
  now_milliseconds: Int,
) -> Int {
  let window = get_window_milliseconds(limiter)
  first_start + { now_milliseconds - first_start } / window * window
}

fn decide(
  limiter: RateLimiter,
  count: Int,
  window_start: Int,
  now_milliseconds: Int,
) -> Decision {
  let limit = limiter.config.max_requests
  case count <= limit {
    True -> Allowed(limit:, remaining: limit - count)
    False -> {
      let left =
        window_start + get_window_milliseconds(limiter) - now_milliseconds
      Denied(limit:, retry_after_seconds: { left + 999 } / 1000)
    }
  }
}

fn remove_expired_counts(
  limiter: RateLimiter,
  now_milliseconds: Int,
) -> Result(Int, RateLimitError) {
  use keys <- try(operations.keys(limiter.counts) |> map_error(store_failed))
  let ended =
    filter(keys, fn(key) { has_ended(limiter, key, now_milliseconds) })
  delete_all(limiter.counts, ended)
}

fn remove_expired_starts(
  limiter: RateLimiter,
  now_milliseconds: Int,
) -> Result(Int, RateLimitError) {
  use starts <- try(get_pairs(limiter.starts) |> map_error(store_failed))
  let idle =
    starts
    |> filter(fn(row) { is_idle(limiter, row, now_milliseconds) })
    |> list.map(fn(row) { row.0 })
  delete_all(limiter.starts, idle)
}

/// A client is idle when its current window has no count
fn is_idle(
  limiter: RateLimiter,
  row: #(String, Int),
  now_milliseconds: Int,
) -> Bool {
  let #(client, first_start) = row
  let window_start = find_window_start(limiter, first_start, now_milliseconds)
  member(limiter.counts, count_key(window_start, client)) == Ok(False)
}

fn delete_all(
  table: Table(String, Int),
  keys: List(String),
) -> Result(Int, RateLimitError) {
  try_each(keys, fn(key) { delete(table, key) })
  |> map_error(store_failed)
  |> replace(length(keys))
}

fn count_key(window_start: Int, client: String) -> String {
  to_string(window_start) <> " " <> client
}

/// True when the window at the front of a count key ended at `now`
fn has_ended(limiter: RateLimiter, key: String, now_milliseconds: Int) -> Bool {
  let window_start =
    split_once(key, " ")
    |> try(fn(parts) { parse(parts.0) })
  case window_start {
    Ok(start) -> start + get_window_milliseconds(limiter) <= now_milliseconds
    // Only `count_key` makes keys, so each key has a window start
    Error(Nil) -> False
  }
}

fn store_failed(error: EtsError) -> RateLimitError {
  StoreFailed(reason: inspect(error))
}

fn get_window_milliseconds(limiter: RateLimiter) -> Int {
  limiter.config.window_seconds * 1000
}

fn duration_to_milliseconds(time: Timestamp) -> Int {
  let #(seconds, nanoseconds) = to_unix_seconds_and_nanoseconds(time)
  seconds * 1000 + nanoseconds / 1_000_000
}
