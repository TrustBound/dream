//// Run from the Dream checkout with scripts/check-example-contracts.sh multi_format.

import controllers/products_controller_test as controllers_products_controller_test
import database_test
import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import main_test
import migrate_test
import models/product_test as models_product_test
import operations/product_operations_test as operations_product_operations_test
import router_test
import services_test
import sql_test
import utilities/response_helpers_test as utilities_response_helpers_test
import views/errors_test as views_errors_test
import views/products/templates/card_test as views_products_templates_card_test
import views/products/templates/index_test as views_products_templates_index_test
import views/products/templates/show_test as views_products_templates_show_test
import views/products/view_test as views_products_view_test

pub fn main() {
  runner.new([
    controllers_products_controller_test.tests(),
    database_test.tests(),
    main_test.tests(),
    migrate_test.tests(),
    models_product_test.tests(),
    operations_product_operations_test.tests(),
    router_test.tests(),
    services_test.tests(),
    sql_test.tests(),
    utilities_response_helpers_test.tests(),
    views_errors_test.tests(),
    views_products_templates_card_test.tests(),
    views_products_templates_index_test.tests(),
    views_products_templates_show_test.tests(),
    views_products_view_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
