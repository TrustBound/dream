//// Run from the Dream checkout with scripts/check-example-contracts.sh streaming.

import controllers/stream_controller_test as controllers_stream_controller_test
import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import main_test
import router_test
import services_test
import views/stream_view_test as views_stream_view_test

pub fn main() {
  runner.new([
    controllers_stream_controller_test.tests(),
    main_test.tests(),
    router_test.tests(),
    services_test.tests(),
    views_stream_view_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
