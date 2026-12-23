import dream_test/reporters/bdd
import dream_test/runner.{
  add_suites_with_config, exit_on_failure, results_reporters, run,
}
import envoy.{get}
import outputs_tests.{one_at_a_time}
import recorded_http/parcels_tests
import recorded_queries/lists_tests

pub fn main() {
  runner.new([parcels_tests.tests()])
  |> add_suites_with_config(one_at_a_time(), [lists_tests.tests()])
  |> add_suites_with_config(one_at_a_time(), output_checks())
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}

/// The output checks compare the reports of a playback run with the
/// outputs that the guides show, so a record run leaves them out. Two of
/// them play back the same recording, and a recording has one recorder at
/// a time, so they run one at a time.
fn output_checks() {
  case get("RECORDER_MODE") {
    Ok("record") -> []
    Ok(_) | Error(Nil) -> [outputs_tests.tests()]
  }
}
