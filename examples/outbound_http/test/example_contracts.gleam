//// Run from the Dream checkout with scripts/check-example-contracts.sh outbound_http.

import controllers/forecasts_controller_test as controllers_forecasts_controller_test
import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import forecast_service_test
import main_test
import router_test
import services_test

pub fn main() {
  runner.new([
    controllers_forecasts_controller_test.tests(),
    forecast_service_test.tests(),
    main_test.tests(),
    router_test.tests(),
    services_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
