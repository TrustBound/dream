//// Run from the Dream checkout with scripts/check-example-contracts.sh custom_context.

import controllers/posts_controller_test as controllers_posts_controller_test
import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import main_test
import middleware/admin_middleware_test as middleware_admin_middleware_test
import middleware/auth_middleware_test as middleware_auth_middleware_test
import router_test
import services_test
import utilities/response_helpers_test as utilities_response_helpers_test
import views/post_view_test as views_post_view_test

pub fn main() {
  runner.new([
    controllers_posts_controller_test.tests(),
    main_test.tests(),
    middleware_admin_middleware_test.tests(),
    middleware_auth_middleware_test.tests(),
    router_test.tests(),
    services_test.tests(),
    utilities_response_helpers_test.tests(),
    views_post_view_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
