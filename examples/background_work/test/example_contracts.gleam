//// Run from the Dream checkout with scripts/check-example-contracts.sh background_work.

import app_test
import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import job_table_test
import job_worker_test
import jobs_controller_test
import main_test
import report_test
import router_test

pub fn main() {
  runner.new([
    app_test.tests(),
    job_table_test.tests(),
    job_worker_test.tests(),
    jobs_controller_test.tests(),
    main_test.tests(),
    report_test.tests(),
    router_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
