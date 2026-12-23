//// Run from the Dream checkout with scripts/check-example-contracts.sh configuration.

import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import links/configuration_test as links_configuration_test
import links/main_test as links_main_test
import links/router_test as links_router_test
import links/services_test as links_services_test
import links/share_controller_test as links_share_controller_test
import links/signing_key_test as links_signing_key_test

pub fn main() {
  runner.new([
    links_configuration_test.tests(),
    links_main_test.tests(),
    links_router_test.tests(),
    links_services_test.tests(),
    links_share_controller_test.tests(),
    links_signing_key_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
