//// Run from the Dream checkout with scripts/check-example-contracts.sh cache.

import catalog_test
import clock_test
import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import main_test
import product_cache_test
import products_controller_test
import router_test
import services_test

pub fn main() {
  runner.new([
    catalog_test.tests(),
    clock_test.tests(),
    main_test.tests(),
    product_cache_test.tests(),
    products_controller_test.tests(),
    router_test.tests(),
    services_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
