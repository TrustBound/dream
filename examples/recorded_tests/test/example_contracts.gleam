//// Run from the Dream checkout with scripts/check-example-contracts.sh recorded_tests.

import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import lists/list_model_test as lists_list_model_test
import lists/lists_controller_test as lists_lists_controller_test
import lists/main_test as lists_main_test
import lists/router_test as lists_router_test
import lists/services_test as lists_services_test
import parcels/carrier_test as parcels_carrier_test
import parcels/main_test as parcels_main_test
import parcels/parcels_controller_test as parcels_parcels_controller_test
import parcels/router_test as parcels_router_test
import parcels/services_test as parcels_services_test

pub fn main() {
  runner.new([
    lists_list_model_test.tests(),
    lists_lists_controller_test.tests(),
    lists_main_test.tests(),
    lists_router_test.tests(),
    lists_services_test.tests(),
    parcels_carrier_test.tests(),
    parcels_main_test.tests(),
    parcels_parcels_controller_test.tests(),
    parcels_router_test.tests(),
    parcels_services_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
