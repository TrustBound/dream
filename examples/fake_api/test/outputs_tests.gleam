//// Compares the outputs that the guide shows, under `test/outputs/`,
//// with the real reports of the suites. The times differ from run to
//// run, so the check leaves them out of both texts.

import contract_tests
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/reporters/bdd.{render}
import dream_test/reporters/types.{BddFull, BddReporterConfig} as _
import dream_test/runner.{new, run, silent}
import dream_test/suite.{type TestSuite}
import dream_test/types.{type AssertionResult}
import dream_test/unit.{describe, it}
import gleam/list.{map, reverse}
import gleam/result.{map_error, try}
import gleam/string.{
  contains, drop_end, ends_with, join, split, split_once, starts_with,
}
import news_tests
import simplifile.{describe_error, read}

pub fn tests() -> TestSuite {
  describe("The outputs in the guide", [
    it("shows the report of the news suite", fn() {
      // Act
      let report = render_report(news_tests.tests())

      // Assert
      report |> matches_output("news")
    }),
    it("shows the report of the contract suite", fn() {
      // Act
      let report = render_report(contract_tests.tests())

      // Assert
      report |> matches_output("contract")
    }),
  ])
}

fn render_report(suite: TestSuite) -> String {
  new([suite])
  |> silent()
  |> run()
  |> fn(report) {
    render(
      config: BddReporterConfig(color: False, mode: BddFull),
      report: report,
    )
  }
  |> without_times
}

/// Compares `report` with `test/outputs/<name>.txt`.
fn matches_output(
  report: String,
  name: String,
) -> Result(AssertionResult, String) {
  use expected <- try(
    read("test/outputs/" <> name <> ".txt")
    |> map_error(describe_error),
  )
  report
  |> should
  |> be_equal(without_times(expected))
  |> or_fail_with("the report should match test/outputs/" <> name <> ".txt")
}

/// The report with the times left out: the time of each test, such as
/// ` (12ms)`, goes away, and the summary line ends with `in 0ms`.
fn without_times(report: String) -> String {
  report
  |> split("\n")
  |> map(line_without_time)
  |> join("\n")
}

fn line_without_time(line: String) -> String {
  case starts_with(line, "Summary: "), split_once(line, " in ") {
    True, Ok(#(counts, _time)) -> counts <> " in 0ms"
    _, _ -> without_test_time(line)
  }
}

// A test line ends with its time in brackets, such as ` (12ms)` or
// ` (1.2s)`, when the test took 1ms or more
fn without_test_time(line: String) -> String {
  case ends_with(line, "s)"), split(line, " (") |> reverse {
    True, [time, ..rest] if rest != [] -> keep_unless_time(line, time, rest)
    _, _ -> line
  }
}

fn keep_unless_time(line: String, time: String, rest: List(String)) -> String {
  case is_time(drop_end(time, 1)) {
    True -> rest |> reverse |> join(" (")
    False -> line
  }
}

fn is_time(text: String) -> Bool {
  case string.first(text) {
    Ok(first) -> contains("0123456789", first)
    Error(Nil) -> False
  }
}
