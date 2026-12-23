//// Run from the Dream checkout with scripts/check-example-contracts.sh websocket_chat.

import controllers/chat_test as controllers_chat_test
import controllers/home_test as controllers_home_test
import controllers/static_controller_test as controllers_static_controller_test
import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import main_test
import router_test
import services/chat_service_test as services_chat_service_test
import services_test
import templates/components/chat_header_test as templates_components_chat_header_test
import templates/components/input_area_test as templates_components_input_area_test
import templates/components/messages_container_test as templates_components_messages_container_test
import templates/components/welcome_screen_test as templates_components_welcome_screen_test
import templates/elements/button_test as templates_elements_button_test
import templates/elements/input_test as templates_elements_input_test
import templates/layouts/page_test as templates_layouts_page_test
import templates/pages/chat_test as templates_pages_chat_test
import views/chat_view_test as views_chat_view_test

pub fn main() {
  runner.new([
    controllers_chat_test.tests(),
    controllers_home_test.tests(),
    controllers_static_controller_test.tests(),
    main_test.tests(),
    router_test.tests(),
    services_chat_service_test.tests(),
    services_test.tests(),
    templates_components_chat_header_test.tests(),
    templates_components_input_area_test.tests(),
    templates_components_messages_container_test.tests(),
    templates_components_welcome_screen_test.tests(),
    templates_elements_button_test.tests(),
    templates_elements_input_test.tests(),
    templates_layouts_page_test.tests(),
    templates_pages_chat_test.tests(),
    views_chat_view_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
