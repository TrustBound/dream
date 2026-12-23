//// Run from the Dream checkout with scripts/check-example-contracts.sh search.

import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import main_test
import notes/notes_controller_test as notes_notes_controller_test
import notes/router_test as notes_router_test
import notes/search_controller_test as notes_search_controller_test
import notes/search_failure_test as notes_search_failure_test
import notes/search_index_test as notes_search_index_test
import notes/services_test as notes_services_test
import notes/store_test as notes_store_test
import notes/views_test as notes_views_test

pub fn main() {
  runner.new([
    main_test.tests(),
    notes_notes_controller_test.tests(),
    notes_router_test.tests(),
    notes_search_controller_test.tests(),
    notes_search_failure_test.tests(),
    notes_search_index_test.tests(),
    notes_services_test.tests(),
    notes_store_test.tests(),
    notes_views_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
