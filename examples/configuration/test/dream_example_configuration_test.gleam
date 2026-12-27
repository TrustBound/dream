import dream_test/reporters/bdd
import dream_test/runner.{exit_on_failure, results_reporters, run}
import share_tests.{local_tests}
import startup_tests

pub fn main() {
  runner.new([
    share_tests.tests(),
    local_tests(),
    startup_tests.tests(),
  ])
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
