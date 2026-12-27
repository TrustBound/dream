//// Router configuration

import context.{type TasksContext}
import controllers/projects_controller
import controllers/static_controller.{serve_public}
import controllers/tags_controller.{
  add_to_task, create_and_add_to_task, get_task_tags, remove_from_task,
}
import controllers/tasks_controller.{
  edit, new_inline, reorder, toggle, update, update_field,
}
import dream/http/request.{Delete, Get, Post, Put}
import dream/router.{type Router, route, router}
import middleware/logging_middleware.{apply_logging_middleware}
import services.{type Services}

/// Register the tasks routes and their middleware in dispatch order.
///
/// ```gleam
/// import router.{create_router}
///
/// pub fn application_routes() {
///   create_router()
/// }
/// ```
pub fn create_router() -> Router(TasksContext, Services) {
  router()
  // Static files
  |> route(
    method: Get,
    path: "/public/**filepath",
    controller: serve_public,
    middleware: [],
  )
  // Main page
  |> route(
    method: Get,
    path: "/",
    controller: tasks_controller.index,
    middleware: [apply_logging_middleware],
  )
  // Tasks routes
  |> route(
    method: Get,
    path: "/tasks/:task_id",
    controller: tasks_controller.show,
    middleware: [apply_logging_middleware],
  )
  |> route(
    method: Get,
    path: "/tasks/:task_id/edit",
    controller: edit,
    middleware: [apply_logging_middleware],
  )
  |> route(
    method: Post,
    path: "/tasks",
    controller: tasks_controller.create,
    middleware: [apply_logging_middleware],
  )
  |> route(
    method: Put,
    path: "/tasks/:task_id",
    controller: update,
    middleware: [apply_logging_middleware],
  )
  |> route(
    method: Delete,
    path: "/tasks/:task_id",
    controller: tasks_controller.delete,
    middleware: [apply_logging_middleware],
  )
  |> route(
    method: Post,
    path: "/tasks/:task_id/toggle",
    controller: toggle,
    middleware: [apply_logging_middleware],
  )
  |> route(
    method: Post,
    path: "/tasks/:task_id/reorder",
    controller: reorder,
    middleware: [apply_logging_middleware],
  )
  |> route(
    method: Get,
    path: "/tasks/new-inline",
    controller: new_inline,
    middleware: [apply_logging_middleware],
  )
  |> route(
    method: Post,
    path: "/tasks/:task_id/update-field",
    controller: update_field,
    middleware: [apply_logging_middleware],
  )
  // Projects routes
  |> route(
    method: Get,
    path: "/projects",
    controller: projects_controller.index,
    middleware: [apply_logging_middleware],
  )
  |> route(
    method: Get,
    path: "/projects/:project_id",
    controller: projects_controller.show,
    middleware: [apply_logging_middleware],
  )
  |> route(
    method: Post,
    path: "/projects",
    controller: projects_controller.create,
    middleware: [apply_logging_middleware],
  )
  |> route(
    method: Delete,
    path: "/projects/:project_id",
    controller: projects_controller.delete,
    middleware: [apply_logging_middleware],
  )
  // Tags routes
  |> route(
    method: Get,
    path: "/tags",
    controller: tags_controller.index,
    middleware: [],
  )
  |> route(
    method: Post,
    path: "/tags",
    controller: tags_controller.create,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/tasks/:task_id/tags",
    controller: get_task_tags,
    middleware: [apply_logging_middleware],
  )
  |> route(
    method: Post,
    path: "/tasks/:task_id/tags",
    controller: add_to_task,
    middleware: [],
  )
  |> route(
    method: Post,
    path: "/tasks/:task_id/tags/create",
    controller: create_and_add_to_task,
    middleware: [],
  )
  |> route(
    method: Delete,
    path: "/tasks/:task_id/tags/:tag_id",
    controller: remove_from_task,
    middleware: [],
  )
}
