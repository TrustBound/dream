//// Run from the Dream checkout with scripts/check-example-contracts.sh database.

import context_helpers_test
import controllers/health_controller_test as controllers_health_controller_test
import controllers/posts_controller_test as controllers_posts_controller_test
import controllers/users_controller_test as controllers_users_controller_test
import database_test
import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import main_test
import migrate_test
import models/post_test as models_post_test
import models/user_test as models_user_test
import operations/post_operations_test as operations_post_operations_test
import operations/user_operations_test as operations_user_operations_test
import router_test
import services_test
import sql_test
import utilities/response_helpers_test as utilities_response_helpers_test
import views/errors_test as views_errors_test
import views/post_view_test as views_post_view_test
import views/user_view_test as views_user_view_test

pub fn main() {
  runner.new([
    context_helpers_test.tests(),
    controllers_health_controller_test.tests(),
    controllers_posts_controller_test.tests(),
    controllers_users_controller_test.tests(),
    database_test.tests(),
    main_test.tests(),
    migrate_test.tests(),
    models_post_test.tests(),
    models_user_test.tests(),
    operations_post_operations_test.tests(),
    operations_user_operations_test.tests(),
    router_test.tests(),
    services_test.tests(),
    sql_test.tests(),
    utilities_response_helpers_test.tests(),
    views_errors_test.tests(),
    views_post_view_test.tests(),
    views_user_view_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
