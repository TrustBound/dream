//// Compares the outputs that the guides show, under `test/outputs/`, with
//// the real reports of the suites in playback mode, and checks that no
//// recording holds a secret. The times differ from run to run, so the
//// check leaves them out of both texts.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/parallel.{type ParallelConfig, ParallelConfig}
import dream_test/reporters/bdd.{render}
import dream_test/reporters/types.{BddFull, BddReporterConfig}
import dream_test/runner.{
  type RunBuilder, add_suites_with_config, new, run, silent,
}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/list.{reverse, sort, try_map}
import gleam/result.{map_error, try}
import gleam/string.{
  compare, concat, contains, drop_end, ends_with, join, lowercase, split,
  split_once, starts_with,
}
import recorded_http/miss_tests as http_miss_tests
import recorded_http/parcels_tests
import recorded_queries/lists_tests
import recorded_queries/miss_tests as query_miss_tests
import simplifile.{describe_error, read}

pub fn tests() -> TestSuite {
  describe("The outputs in the guides", [
    it("shows the report of the parcels suite", fn() {
      // Act
      let suite = new([parcels_tests.tests()])

      // Assert
      suite |> matches_output("http_playback")
    }),
    it("shows the report of requests with no recording", fn() {
      // Act
      let suite = new([http_miss_tests.tests()])

      // Assert
      suite |> matches_output("http_miss")
    }),
    it("shows the report of the lists suite", fn() {
      // Act
      let suite =
        new([])
        |> add_suites_with_config(one_at_a_time(), [lists_tests.tests()])

      // Assert
      suite |> matches_output("queries_playback")
    }),
    it("shows the report of a query with no recording", fn() {
      // Act
      let suite = new([query_miss_tests.tests()])

      // Assert
      suite |> matches_output("queries_miss")
    }),
    it("keeps the carrier token out of the HTTP recordings", fn() {
      // Arrange
      use text <- try(read_directory("test/recordings/carrier"))
      // Act
      let actual_value = #(
        contains(lowercase(text), "authorization"),
        contains(text, "test-carrier-token"),
      )

      // Assert
      actual_value
      |> should
      |> be_equal(#(False, False))
      |> or_fail_with("no HTTP recording should hold the token")
    }),
    it("keeps the share tokens out of the query recording", fn() {
      // Arrange
      use text <- try(read_directory("test/recordings/queries"))
      // A recording keeps each cell as hex: 5b68696464656e5d is "[hidden]"
      // Act
      let actual_value = contains(text, "5b68696464656e5d")

      // Assert
      actual_value
      |> should
      |> be_equal(True)
      |> or_fail_with("the recording should hold [hidden] for the token")
    }),
  ])
}

/// The lists tests share one database, and the output checks share one
/// recording, so each of these suites runs one test at a time, in order.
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
  |> list.map(fn(line) {
    case starts_with(line, "Summary: "), split_once(line, " in ") {
      True, Ok(#(counts, _time)) -> counts <> " in 0ms"
      _, _ -> without_test_time(line)
    }
  })
  |> join("\n")
}

// A test line ends with its time in brackets, such as ` (12ms)` or
// ` (1.2s)`, when the test took 1ms or more
fn without_test_time(line: String) -> String {
  case ends_with(line, "s)") {
    False -> line
    True -> remove_time(line)
  }
}

fn is_time(text: String) -> Bool {
  case string.first(text) {
    Ok(first) -> contains("0123456789", first)
    Error(Nil) -> False
  }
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

fn remove_time_suffix(time, rest, line: String) {
  case is_time(drop_end(time, 1)) {
    True -> rest |> reverse |> join(" (")
    False -> line
  }
}

fn remove_time(line: String) {
  case split(line, " (") |> reverse {
    [time, ..rest] -> remove_time_suffix(time, rest, line)
    [] -> line
  }
}
