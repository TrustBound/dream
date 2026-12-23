//// The rate limit of the guide "Add a cache and a rate limit": the limit,
//// the 429 with Retry-After, the new window, counts at the same time, and
//// the sweep.

import app_request.{describe_answer, get_from}
import clock.{FixedClock}
import dream_test/context.{setup}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/types.{type AssertionResult}
import dream_test/unit_context.{describe, it}
import gleam/erlang/process.{new_subject, receive, send, spawn}
import gleam/list.{append, count, each, map, repeat, try_each}
import gleam/result.{map_error, replace_error, try}
import gleam/string.{concat, inspect}
import gleam/time/duration
import gleam/time/timestamp.{type Timestamp, add, from_unix_seconds}
import services.{type Services}
import services/rate_limiter_service.{
  type Decision, type RateLimiter, Allowed, Denied, count_request,
  default_config, new, sweep,
}
import simplifile.{describe_error, read}

pub fn tests() -> TestSuite {
  describe("Rate limit", setup(start_app, teardown: stop_app), [
    it(
      "allows 10 requests, answers 429 until the window ends",
      fn(services: Services) {
        // Arrange
        let first_eleven =
          repeat(Nil, 11)
          |> map(fn(_) { get_api(services, 0, "203.0.113.7") })
        let later = [
          get_api(services, 30, "203.0.113.7"),
          get_api(services, 60, "203.0.113.7"),
        ]

        // Act
        let actual_value = append(first_eleven, later)

        // Assert
        actual_value |> match_output("rate_limit")
      },
    ),
    it("counts each client on its own", fn(services: Services) {
      // Arrange
      repeat(Nil, 11)
      |> each(fn(_) { get_api(services, 0, "198.51.100.1") })

      // Act
      let actual_value = get_api(services, 0, "198.51.100.2")

      // Assert
      actual_value
      |> should
      |> be_equal("after 0 s: 200, remaining 9\n")
      |> or_fail_with("another client should have its own count")
    }),
    // These two tests make tables of their own: a sweep must not delete
    // the rows of the other tests
    it(
      "allows exactly 10 of 100 requests that arrive at the same time",
      fn(_services: Services) {
        // Arrange
        use limiter <- try(new_limiter("rate_limit_concurrent"))

        let decisions = count_at_the_same_time(limiter, "192.0.2.50", 100)

        // Act
        let actual_value =
          decisions
          |> count(is_allowed)

        // Assert
        actual_value
        |> should
        |> be_equal(10)
        |> or_fail_with("exactly 10 requests should get through")
      },
    ),
    it("sweeps the rows of windows that ended", fn(_services: Services) {
      // Arrange
      use limiter <- try(new_limiter("rate_limit_sweep"))
      let counted =
        ["192.0.2.1", "192.0.2.2", "192.0.2.3"]
        |> try_each(fn(client) { count_request(limiter, client, at(1000)) })

      let before_the_end = sweep(limiter, at(1059))
      let at_the_end = sweep(limiter, at(1060))

      // Act
      let actual_value = #(counted, before_the_end, at_the_end)

      // Assert
      actual_value
      |> should
      |> be_equal(#(Ok(Nil), Ok(0), Ok(6)))
      |> or_fail_with(
        "the sweep should delete 3 counts and 3 starts at second 60",
      )
    }),
    it(
      "answers the public page with no rate limit headers",
      fn(services: Services) {
        // Act
        let actual_value =
          get_from(services, "/", "192.0.2.99")
          |> describe_answer(0, _)

        // Assert
        actual_value
        |> should
        |> be_equal("after 0 s: 200\n")
        |> or_fail_with("GET / should have no rate limit")
      },
    ),
  ])
}

fn start_app() -> Result(Services, String) {
  services.start_services(
    "rate_limit_test",
    default_config(),
    FixedClock(start_time()),
  )
}

/// A rate limiter with tables of its own, owned by the test process
fn new_limiter(name: String) -> Result(RateLimiter, String) {
  new(name, default_config())
  |> map_error(inspect)
}

fn stop_app(services: Services) -> Result(Nil, String) {
  Ok(services.stop_services(services))
}

fn start_time() -> Timestamp {
  from_unix_seconds(1_800_000_000)
}

/// The time `seconds` after the start, far from the other tests
fn at(seconds: Int) -> Timestamp {
  add(start_time(), duration.seconds(seconds))
}

/// `GET /api` from `address`, `second` seconds after the start
fn get_api(services: Services, second: Int, address: String) -> String {
  services.Services(..services, clock: FixedClock(at(second)))
  |> get_from("/api", address)
  |> describe_answer(second, _)
}

/// Counts `total` requests of `client`, each in its own process, all at the
/// same time
fn count_at_the_same_time(
  limiter: RateLimiter,
  client: String,
  total: Int,
) -> List(Result(Decision, String)) {
  let answers = new_subject()
  repeat(Nil, total)
  |> each(fn(_) {
    spawn(fn() {
      count_request(limiter, client, at(0))
      |> send(answers, _)
    })
  })
  repeat(Nil, total)
  |> map(fn(_) {
    receive(answers, within: 1000)
    |> replace_error("no answer in 1 second")
    |> try(map_error(_, inspect))
  })
}

fn is_allowed(decision: Result(Decision, String)) -> Bool {
  case decision {
    Ok(Allowed(..)) -> True
    Ok(Denied(..)) | Error(_) -> False
  }
}

/// Compares the answers with `test/outputs/<name>.txt`
fn match_output(
  answers: List(String),
  name: String,
) -> Result(AssertionResult, String) {
  use expected <- try(
    read("test/outputs/" <> name <> ".txt")
    |> map_error(describe_error),
  )
  concat(answers)
  |> should
  |> be_equal(expected)
  |> or_fail_with("the answers should match test/outputs/" <> name <> ".txt")
}
