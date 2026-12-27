//// Run from the Dream checkout with scripts/check-example-contracts.sh rate_limiter.

import clock_test
import controllers/api_controller_test as controllers_api_controller_test
import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import main_test
import middleware/rate_limit_middleware_test as middleware_rate_limit_middleware_test
import router_test
import services/rate_limiter_service_test as services_rate_limiter_service_test
import services_test
import views/api_view_test as views_api_view_test

pub fn main() {
  runner.new([
    clock_test.tests(),
    controllers_api_controller_test.tests(),
    main_test.tests(),
    middleware_rate_limit_middleware_test.tests(),
    router_test.tests(),
    services_rate_limiter_service_test.tests(),
    services_test.tests(),
    views_api_view_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
