//// Run from the Dream checkout with scripts/check-example-contracts.sh deployment.

import dream_example_deployment_test
import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import migrate_test

pub fn main() {
  runner.new([dream_example_deployment_test.tests(), migrate_test.tests()])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
