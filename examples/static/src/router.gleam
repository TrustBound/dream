//// Routes for the static application.

import controllers/static_controller.{
  get_health_status, handle_assets, handle_css_only, handle_image_file,
  handle_photo, handle_public, handle_single_file, handle_with_custom_404,
}
import dream/context.{type EmptyContext}
import dream/http/request.{Get}
import dream/router.{type EmptyServices, type Router, route, router}

/// Register the static routes and their middleware in dispatch order.
///
/// ```gleam
/// import router.{create_router}
///
/// pub fn application_routes() {
///   create_router()
/// }
/// ```
pub fn create_router() -> Router(EmptyContext, EmptyServices) {
  router()
  // Multi-segment named wildcard: **filepath
  |> route(
    method: Get,
    path: "/public/**filepath",
    controller: handle_public,
    middleware: [],
  )
  // Multi-segment named wildcard: **filepath (no index)
  |> route(
    method: Get,
    path: "/assets/**filepath",
    controller: handle_assets,
    middleware: [],
  )
  // Single-segment named wildcard: *filename
  |> route(
    method: Get,
    path: "/files/*filename",
    controller: handle_single_file,
    middleware: [],
  )
  // Single-segment anonymous wildcard: *
  |> route(
    method: Get,
    path: "/health/*/status",
    controller: get_health_status,
    middleware: [],
  )
  // Extension pattern: *.ext
  |> route(
    method: Get,
    path: "/css/*.css",
    controller: handle_css_only,
    middleware: [],
  )
  // Brace expansion extension: *.{ext1,ext2}
  |> route(
    method: Get,
    path: "/images/*.{jpg,png,gif,svg}",
    controller: handle_image_file,
    middleware: [],
  )
  // Multi-wildcard + extension in middle
  |> route(
    method: Get,
    path: "/photos/**/*.{jpg,png}",
    controller: handle_photo,
    middleware: [],
  )
  // Custom 404 example
  |> route(
    method: Get,
    path: "/custom/**filepath",
    controller: handle_with_custom_404,
    middleware: [],
  )
}
