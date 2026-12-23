//// Run from the Dream checkout with scripts/check-example-contracts.sh streaming_capabilities.

import controllers/stream_controller_test as controllers_stream_controller_test
import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import main_test
import middleware/transform_middleware_test as middleware_transform_middleware_test
import router_test
import services_test

pub fn main() {
  runner.new([
    controllers_stream_controller_test.tests(),
    main_test.tests(),
    middleware_transform_middleware_test.tests(),
    router_test.tests(),
    services_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
