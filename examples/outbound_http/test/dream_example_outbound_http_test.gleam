import dream_test/reporters/bdd
import dream_test/runner.{exit_on_failure, results_reporters, run}
import forecasts_tests.{client_tests, slow_service_tests, tests}

pub fn main() {
  runner.new([
    tests(),
    client_tests(),
    slow_service_tests(),
  ])
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
