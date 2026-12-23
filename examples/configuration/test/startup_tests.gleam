//// The links app at startup: each wrong setting stops it with a message
//// and exit status 1. Each test runs the app in a new VM with its own
//// environment, so the tests never change the environment of the test
//// run.

import dream_test/context.{value}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/types.{type AssertionResult}
import dream_test/unit_context.{describe, it}
import gleam/list.{filter, key_set}
import gleam/result
import startup.{first_line, read_output, run_app}

/// A directory with no `.env` file.
const no_env_file = "test/fixtures"

pub fn tests() -> TestSuite {
  describe("Startup", value(valid_settings()), [
    it("stops when SIGNING_KEY is not set", fn(settings) {
      // Arrange
      let variables = remove_setting(settings, "SIGNING_KEY")

      // Act
      let result = run_app(no_env_file, variables)

      // Assert
      result |> stop_with("missing_signing_key")
    }),
    it("stops when PORT is not a number", fn(settings) {
      // Arrange
      let variables = key_set(settings, "PORT", "eighty")

      // Act
      let result = run_app(no_env_file, variables)

      // Assert
      result |> stop_with("port_not_a_number")
    }),
    it("stops when PORT is out of range", fn(settings) {
      // Arrange
      let variables = key_set(settings, "PORT", "70000")

      // Act
      let result = run_app(no_env_file, variables)

      // Assert
      result |> stop_with("port_out_of_range")
    }),
    it("stops when SITE_URL has no scheme", fn(settings) {
      // Arrange
      let variables = key_set(settings, "SITE_URL", "links.example.com")

      // Act
      let result = run_app(no_env_file, variables)

      // Assert
      result |> stop_with("site_url_without_scheme")
    }),
    it("stops when SIGNING_KEY is too short", fn(settings) {
      // Arrange
      let variables = key_set(settings, "SIGNING_KEY", "secret")

      // Act
      let result = run_app(no_env_file, variables)

      // Assert
      result |> stop_with("signing_key_too_short")
    }),
    it("stops when a line of .env is not valid", fn(_settings) {
      // Arrange
      let variables = []

      // Act
      let result = run_app("test/fixtures/invalid_env_file", variables)

      // Assert
      result |> stop_with("invalid_env_file")
    }),
    it("starts with .env, and the environment wins over the file", fn(_) {
      // Arrange
      let variables = [#("PORT", "4323")]

      // Act
      let line = first_line("test/fixtures/with_env_file", variables)

      // Assert
      line |> show_output("startup")
    }),
  ])
}

/// Every setting, with a valid value.
fn valid_settings() -> List(#(String, String)) {
  [
    #("SITE_URL", "https://links.example.com"),
    #("SIGNING_KEY", "test-signing-key-0123456789abcdef"),
  ]
}

fn remove_setting(
  settings: List(#(String, String)),
  name: String,
) -> List(#(String, String)) {
  filter(settings, fn(setting) { setting.0 != name })
}

/// Passes when the app stopped with exit status 1 and printed
/// `test/outputs/<name>.txt`.
fn stop_with(
  result: #(Int, String),
  name: String,
) -> Result(AssertionResult, String) {
  use output <- result.try(read_output(name))
  result
  |> should
  |> be_equal(#(1, output))
  |> or_fail_with("the app should stop with status 1 and print " <> name)
}

/// Passes when `text` is `test/outputs/<name>.txt`.
fn show_output(text: String, name: String) -> Result(AssertionResult, String) {
  use output <- result.try(read_output(name))
  text
  |> should
  |> be_equal(output)
  |> or_fail_with("the app should print " <> name)
}
