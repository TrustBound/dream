//// Compares the outputs that the guide shows, under `test/outputs/`, with
//// the real reports of the suites in playback mode, and checks that the
//// recordings hold no times. The times of a report differ from run to
//// run, so the check leaves them out of both texts.

import down_tests
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/parallel.{type ParallelConfig, ParallelConfig}
import dream_test/reporters/bdd.{render}
import dream_test/reporters/types.{BddFull, BddReporterConfig}
import dream_test/runner.{
  type RunBuilder, add_suites_with_config, new, run, silent,
}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/list.{length, reverse, sort, try_map}
import gleam/result.{map_error, try}
import gleam/string.{
  compare, concat, contains, ends_with, join, slice, split, split_once,
  starts_with,
}
import search_tests
import simplifile.{describe_error, read}

pub fn tests() -> TestSuite {
  describe("The outputs in the guide", [
    it("shows the report of the search suite", fn() {
      // Act
      let suite = new([search_tests.tests()])

      // Assert
      suite |> matches_output("search_playback")
    }),
    it("shows the report of the suite with search down", fn() {
      // Act
      let suite =
        new([])
        |> add_suites_with_config(one_at_a_time(), [down_tests.tests()])

      // Assert
      suite |> matches_output("search_down")
    }),
    it("keeps the times out of the recordings", fn() {
      // Arrange
      use search <- try(read_directory("test/recordings/notes_search"))
      use write <- try(read_directory("test/recordings/notes_write"))
      let text = search <> write

      // Act
      let actual_value = #(
        contains(text, "[\"date\","),
        length(split(text, "took\\\":")),
        length(split(text, "took\\\":0,")),
      )

      // Assert
      actual_value
      |> should
      |> be_equal(#(False, 4, 4))
      |> or_fail_with("no recording should hold a date or a took time")
    }),
  ])
}

/// The suites whose note IDs follow the order of the tests run one test
/// at a time, in order.
pub fn one_at_a_time() -> ParallelConfig {
  ParallelConfig(max_concurrency: 1, default_timeout_ms: 10_000)
}

/// Compares the report of the suites with `test/outputs/<name>.txt`.
fn matches_output(builder: RunBuilder, name: String) {
  let report =
    builder
    |> silent()
    |> run()
    |> fn(report) {
      render(
        config: BddReporterConfig(color: False, mode: BddFull),
        report: report,
      )
    }
    |> without_times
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
  |> list.map(without_time)
  |> join("\n")
}

fn without_time(line: String) -> String {
  case starts_with(line, "Summary: "), split_once(line, " in ") {
    True, Ok(#(counts, _time)) -> counts <> " in 0ms"
    _, _ -> without_test_time(line)
  }
}

// A test line ends with its time in brackets, such as ` (12ms)` or
// ` (1.2s)`, when the test took 1ms or more
fn without_test_time(line: String) -> String {
  case split(line, " (") |> reverse {
    [last, first, ..rest] -> drop_time(line, [first, ..rest], last)
    _ -> line
  }
}

fn drop_time(line: String, reversed_parts: List(String), last: String) {
  case is_time(last) {
    True -> reversed_parts |> reverse |> join(" (")
    False -> line
  }
}

fn is_time(text: String) -> Bool {
  ends_with(text, "s)") && contains("0123456789", slice(text, 0, 1))
}

fn read_directory(directory: String) -> Result(String, String) {
  use names <- try(
    simplifile.read_directory(directory)
    |> map_error(describe_error),
  )
  names
  |> sort(compare)
  |> try_map(fn(name) {
    read(directory <> "/" <> name)
    |> map_error(describe_error)
  })
  |> result.map(concat)
}
