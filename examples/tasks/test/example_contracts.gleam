//// Run from the Dream checkout with scripts/check-example-contracts.sh tasks.

import config_test
import context_test
import controllers/projects_controller_test as controllers_projects_controller_test
import controllers/static_controller_test as controllers_static_controller_test
import controllers/tags_controller_test as controllers_tags_controller_test
import controllers/tasks_controller_test as controllers_tasks_controller_test
import dream_test/reporters/bdd
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, max_concurrency, results_reporters, run,
}
import main_test
import middleware/logging_middleware_test as middleware_logging_middleware_test
import migrate_test
import models/project/project_model_test as models_project_project_model_test
import models/project/sql_test as models_project_sql_test
import models/tag/sql_test as models_tag_sql_test
import models/tag/tag_model_test as models_tag_tag_model_test
import models/task/sql_test as models_task_sql_test
import models/task/task_model_test as models_task_task_model_test
import operations/reorder_tasks_test as operations_reorder_tasks_test
import operations/tag_operations_test as operations_tag_operations_test
import operations/task_operations_test as operations_task_operations_test
import router_test
import services/database_test as services_database_test
import services_test
import templates/components/form_components_test as templates_components_form_components_test
import templates/components/layout_components_test as templates_components_layout_components_test
import templates/components/project_card_test as templates_components_project_card_test
import templates/components/project_components_test as templates_components_project_components_test
import templates/components/project_form_test as templates_components_project_form_test
import templates/components/project_list_test as templates_components_project_list_test
import templates/components/tag_components_test as templates_components_tag_components_test
import templates/components/tag_list_test as templates_components_tag_list_test
import templates/components/tag_selector_test as templates_components_tag_selector_test
import templates/components/task_card_test as templates_components_task_card_test
import templates/components/task_components_test as templates_components_task_components_test
import templates/components/task_edit_form_test as templates_components_task_edit_form_test
import templates/components/task_editor_test as templates_components_task_editor_test
import templates/components/task_form_test as templates_components_task_form_test
import templates/components/task_list_test as templates_components_task_list_test
import templates/elements/badge_test as templates_elements_badge_test
import templates/elements/button_test as templates_elements_button_test
import templates/elements/card_test as templates_elements_card_test
import templates/elements/checkbox_test as templates_elements_checkbox_test
import templates/elements/date_display_test as templates_elements_date_display_test
import templates/elements/icon_test as templates_elements_icon_test
import templates/elements/input_test as templates_elements_input_test
import templates/elements/list_item_test as templates_elements_list_item_test
import templates/elements/modal_test as templates_elements_modal_test
import templates/elements/option_item_test as templates_elements_option_item_test
import templates/elements/paragraph_test as templates_elements_paragraph_test
import templates/elements/priority_badge_test as templates_elements_priority_badge_test
import templates/elements/select_test as templates_elements_select_test
import templates/elements/tag_button_test as templates_elements_tag_button_test
import templates/elements/textarea_test as templates_elements_textarea_test
import templates/layouts/footer_test as templates_layouts_footer_test
import templates/layouts/main_wrapper_test as templates_layouts_main_wrapper_test
import templates/layouts/nav_test as templates_layouts_nav_test
import templates/layouts/page_test as templates_layouts_page_test
import templates/layouts/scripts_test as templates_layouts_scripts_test
import templates/pages/error_test as templates_pages_error_test
import templates/pages/index_test as templates_pages_index_test
import templates/pages/project_test as templates_pages_project_test
import utilities/form_parser_test as utilities_form_parser_test
import utilities/html_helpers_test as utilities_html_helpers_test
import utilities/response_helpers_test as utilities_response_helpers_test
import views/errors_test as views_errors_test
import views/project_view_test as views_project_view_test
import views/tag_view_test as views_tag_view_test
import views/task_view_test as views_task_view_test

pub fn main() {
  runner.new([
    config_test.tests(),
    context_test.tests(),
    controllers_projects_controller_test.tests(),
    controllers_static_controller_test.tests(),
    controllers_tags_controller_test.tests(),
    controllers_tasks_controller_test.tests(),
    main_test.tests(),
    middleware_logging_middleware_test.tests(),
    migrate_test.tests(),
    models_project_project_model_test.tests(),
    models_project_sql_test.tests(),
    models_tag_sql_test.tests(),
    models_tag_tag_model_test.tests(),
    models_task_sql_test.tests(),
    models_task_task_model_test.tests(),
    operations_reorder_tasks_test.tests(),
    operations_tag_operations_test.tests(),
    operations_task_operations_test.tests(),
    router_test.tests(),
    services_database_test.tests(),
    services_test.tests(),
    templates_components_form_components_test.tests(),
    templates_components_layout_components_test.tests(),
    templates_components_project_card_test.tests(),
    templates_components_project_components_test.tests(),
    templates_components_project_form_test.tests(),
    templates_components_project_list_test.tests(),
    templates_components_tag_components_test.tests(),
    templates_components_tag_list_test.tests(),
    templates_components_tag_selector_test.tests(),
    templates_components_task_card_test.tests(),
    templates_components_task_components_test.tests(),
    templates_components_task_edit_form_test.tests(),
    templates_components_task_editor_test.tests(),
    templates_components_task_form_test.tests(),
    templates_components_task_list_test.tests(),
    templates_elements_badge_test.tests(),
    templates_elements_button_test.tests(),
    templates_elements_card_test.tests(),
    templates_elements_checkbox_test.tests(),
    templates_elements_date_display_test.tests(),
    templates_elements_icon_test.tests(),
    templates_elements_input_test.tests(),
    templates_elements_list_item_test.tests(),
    templates_elements_modal_test.tests(),
    templates_elements_option_item_test.tests(),
    templates_elements_paragraph_test.tests(),
    templates_elements_priority_badge_test.tests(),
    templates_elements_select_test.tests(),
    templates_elements_tag_button_test.tests(),
    templates_elements_textarea_test.tests(),
    templates_layouts_footer_test.tests(),
    templates_layouts_main_wrapper_test.tests(),
    templates_layouts_nav_test.tests(),
    templates_layouts_page_test.tests(),
    templates_layouts_scripts_test.tests(),
    templates_pages_error_test.tests(),
    templates_pages_index_test.tests(),
    templates_pages_project_test.tests(),
    utilities_form_parser_test.tests(),
    utilities_html_helpers_test.tests(),
    utilities_response_helpers_test.tests(),
    views_errors_test.tests(),
    views_project_view_test.tests(),
    views_tag_view_test.tests(),
    views_task_view_test.tests(),
  ])
  |> max_concurrency(1)
  |> default_timeout_ms(30_000)
  |> results_reporters([bdd.new()])
  |> exit_on_failure()
  |> run()
}
