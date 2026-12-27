//// API design rule 3: build with a pipe, end with one call. The calls are
//// the matchers of dream_test.
//// The functions and types below the example stand in for a real package,
//// so the test needs no database and no network.

import gleam/string.{trim}

pub type MatchResult(value) {
  MatchOk(value)
  MatchFailed(String)
}

pub type AssertionResult {
  AssertionOk
  AssertionFailed(String)
}

pub fn trims_whitespace() -> AssertionResult {
  "  hello  "
  |> trim()
  |> should
  |> be_equal("hello")
  |> or_fail_with("Should remove surrounding whitespace")
}

pub fn should(value: value) -> MatchResult(value) {
  MatchOk(value)
}

pub fn be_equal(
  result: MatchResult(value),
  expected: value,
) -> MatchResult(value) {
  case result {
    MatchOk(value) if value == expected -> MatchOk(value)
    MatchOk(_) -> MatchFailed("not equal")
    MatchFailed(reason) -> MatchFailed(reason)
  }
}

pub fn or_fail_with(
  result: MatchResult(value),
  message: String,
) -> AssertionResult {
  case result {
    MatchOk(_) -> AssertionOk
    MatchFailed(_) -> AssertionFailed(message)
  }
}
