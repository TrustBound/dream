//// Projects controller - HTTP handlers with HTMX support

import context.{type TasksContext}
import dream/http/api.{
  type Request, type Response, create_empty_response, create_html_response,
  no_content, ok, require_int,
}
import gleam/option.{None}
import gleam/result
import models/project/project_model.{get, list}
import models/tag/tag_model.{get_tags_for_task}
import models/task/task_model.{find_by_project}
import services.{type Services}
import types/project.{ProjectData}
import types/tag.{type Tag}
import types/task.{type Task}
import utilities/response_helpers.{handle_error}
import views/project_view.{card, create_show_page, find_page}

/// List all projects
///
/// ```gleam
/// import controllers/projects_controller.{index}
///
/// pub fn handle_request(request, context, services) {
///   index(request, context, services)
/// }
/// ```
pub fn index(
  _request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  case list(services.database) {
    Ok(projects) -> create_html_response(ok, find_page(projects))
    Error(failure) -> handle_error(failure)
  }
}

/// Show single project
///
/// ```gleam
/// import controllers/projects_controller.{show}
///
/// pub fn handle_request(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use project_id <- result.try(require_int(request, "project_id"))
    use project <- result.try(get(project_id, services.database))
    use tasks <- result.try(find_by_project(project.id, services.database))

    let tags_by_task = build_tags_by_task(services, tasks)
    Ok(#(project, tasks, tags_by_task))
  }

  case result {
    Ok(#(project, tasks, tags_by_task)) ->
      create_html_response(ok, create_show_page(project, tasks, tags_by_task))
    Error(failure) -> handle_error(failure)
  }
}

/// Create a new project
///
/// ```gleam
/// import controllers/projects_controller.{create}
///
/// pub fn handle_request(request, context, services) {
///   create(request, context, services)
/// }
/// ```
pub fn create(
  _request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  // Placeholder - would need JSON/form validation
  let data = ProjectData(name: "New Project", description: None, color: None)

  case project_model.create(data, services.database) {
    Ok(project) -> create_html_response(ok, card(project))
    Error(failure) -> handle_error(failure)
  }
}

/// Delete a project
///
/// ```gleam
/// import controllers/projects_controller.{delete}
///
/// pub fn handle_request(request, context, services) {
///   delete(request, context, services)
/// }
/// ```
pub fn delete(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use project_id <- result.try(require_int(request, "project_id"))
    project_model.delete(project_id, services.database)
  }

  case result {
    Ok(_) -> create_empty_response(no_content)
    Error(failure) -> handle_error(failure)
  }
}

fn build_tags_by_task(
  services: Services,
  tasks: List(Task),
) -> List(#(Int, List(Tag))) {
  case tasks {
    [] -> []
    [task, ..rest] -> {
      let tags =
        get_tags_for_task(task.id, services.database)
        |> result.unwrap([])
      [#(task.id, tags), ..build_tags_by_task(services, rest)]
    }
  }
}
