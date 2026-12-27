import dream_test/reporters/bdd
import dream_test/runner.{exit_on_failure, results_reporters, run}
import jobs_tests.{tests}

pub fn main() {
  runner.new([tests()])
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
