//// The services of the app: the rate limiter and the clock. One process
//// owns the tables of the rate limit, lives as long as the app, and deletes the
//// rows of ended windows once in each window.

import clock.{type Clock}
import gleam/erlang/process.{
  type Subject, new_subject, receive, receive_forever, send, send_after, spawn,
}
import gleam/io.{println_error}
import gleam/result.{flatten, replace_error}
import gleam/string.{inspect}
import services/rate_limiter_service.{
  type RateLimitConfig, type RateLimiter, StoreFailed, new,
}

/// The request handlers share the rate limiter and its clock.
pub type Services {
  /// Provide the rate limiter and its clock to the controllers.
  Services(
    rate_limiter: RateLimiter,
    clock: Clock,
    /// The process that owns the tables. Send it `Stop` to end it.
    table_owner: Subject(OwnerMessage),
  )
}

/// The messages of the process that owns the tables
pub type OwnerMessage {
  /// Delete the rows of ended windows
  Sweep
  /// End the process. The tables go away with it.
  Stop
}

/// Starts the process that owns the tables, and gives the services that
/// hold it.
///
/// ```gleam
/// import services.{start_services}
///
/// pub fn configure_application(config, clock) {
///   start_services("demo_cache", config, clock)
/// }
/// ```
pub fn start_services(
  table_name: String,
  config: RateLimitConfig,
  clock: Clock,
) -> Result(Services, String) {
  let reply = new_subject()
  spawn(fn() { init_tables(table_name, config, clock, reply) })
  receive(reply, within: 5000)
  |> replace_error("The table owner did not start in 5 seconds")
  |> flatten
}

/// Stops the process that owns the tables
///
/// ```gleam
/// import services.{stop_services}
///
/// pub fn configure_application(services) {
///   stop_services(services)
/// }
/// ```
pub fn stop_services(services: Services) -> Nil {
  send(services.table_owner, Stop)
}

/// Runs in the owner process: makes the tables, sends the services back,
/// then sweeps once in each window until it gets `Stop`
fn init_tables(
  table_name: String,
  config: RateLimitConfig,
  clock: Clock,
  reply: Subject(Result(Services, String)),
) -> Nil {
  let messages = new_subject()
  case new(table_name, config) {
    Ok(limiter) -> {
      send(
        reply,
        Ok(Services(rate_limiter: limiter, clock:, table_owner: messages)),
      )
      run_until_sweep(messages, limiter, clock, config.window_seconds * 1000)
    }
    Error(error) -> send(reply, Error(inspect(error)))
  }
}

fn run_until_sweep(
  messages: Subject(OwnerMessage),
  limiter: RateLimiter,
  clock: Clock,
  interval_milliseconds: Int,
) -> Nil {
  send_after(messages, interval_milliseconds, Sweep)
  case receive_forever(messages) {
    Sweep -> sweep(messages, limiter, clock, interval_milliseconds)
    Stop -> Nil
  }
}

fn sweep(
  messages: Subject(OwnerMessage),
  limiter: RateLimiter,
  clock: Clock,
  interval_milliseconds: Int,
) -> Nil {
  case rate_limiter_service.sweep(limiter, clock.read_time(clock)) {
    Ok(_deleted) ->
      run_until_sweep(messages, limiter, clock, interval_milliseconds)
    // This process owns the tables, so they cannot be gone here
    Error(StoreFailed(reason:)) -> println_error("The sweep failed: " <> reason)
  }
}
