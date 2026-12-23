import cache_tests.{tests}
import dream_test/reporters/bdd
import dream_test/runner.{exit_on_failure, results_reporters, run}

pub fn main() {
  runner.new([tests()])
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
