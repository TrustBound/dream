//// Static file serving controllers for the example app

import dream/context.{type EmptyContext}
import dream/controllers/static.{
  default_config, remove_index, serve, set_custom_404, set_directory_listing,
}
import dream/http/error.{get_error_message}
import dream/http/request.{type Request, get_param}
import dream/http/response.{type Response, create_html_response}
import dream/http/status.{bad_request, not_found, ok}
import dream/router.{type EmptyServices}
import gleam/string.{replace}

/// Serve files from /public with directory listing
///
/// ```gleam
/// import controllers/static_controller.{handle_public}
///
/// pub fn handle_request(request, context, services) {
///   handle_public(request, context, services)
/// }
/// ```
pub fn handle_public(
  request: Request,
  context: EmptyContext,
  services: EmptyServices,
) -> Response {
  case get_param(request, "filepath") {
    Ok(param) ->
      serve(
        request: request,
        context: context,
        services: services,
        root: "./public",
        filepath: param.raw,
        config: default_config() |> set_directory_listing(),
      )
    Error(failure) ->
      create_html_response(
        bad_request,
        "<h1>Error</h1><p>" <> get_error_message(failure) <> "</p>",
      )
  }
}

/// Serve files from /assets without index serving
///
/// ```gleam
/// import controllers/static_controller.{handle_assets}
///
/// pub fn handle_request(request, context, services) {
///   handle_assets(request, context, services)
/// }
/// ```
pub fn handle_assets(
  request: Request,
  context: EmptyContext,
  services: EmptyServices,
) -> Response {
  case get_param(request, "filepath") {
    Ok(param) ->
      serve(
        request: request,
        context: context,
        services: services,
        root: "./assets",
        filepath: param.raw,
        config: default_config() |> remove_index(),
      )
    Error(failure) ->
      create_html_response(
        bad_request,
        "<h1>Error</h1><p>" <> get_error_message(failure) <> "</p>",
      )
  }
}

/// Single-segment named wildcard: /files/*filename
///
/// ```gleam
/// import controllers/static_controller.{handle_single_file}
///
/// pub fn handle_request(request, context, services) {
///   handle_single_file(request, context, services)
/// }
/// ```
pub fn handle_single_file(
  request: Request,
  context: EmptyContext,
  services: EmptyServices,
) -> Response {
  case get_param(request, "filename") {
    Ok(param) ->
      serve(
        request: request,
        context: context,
        services: services,
        root: "./public",
        filepath: param.raw,
        config: default_config(),
      )
    Error(failure) ->
      create_html_response(
        bad_request,
        "<h1>Error</h1><p>" <> get_error_message(failure) <> "</p>",
      )
  }
}

/// Single-segment anonymous wildcard: /health/*/status
/// No parameters captured, extract from path
///
/// ```gleam
/// import controllers/static_controller.{get_health_status}
///
/// pub fn handle_request(request, context, services) {
///   get_health_status(request, context, services)
/// }
/// ```
pub fn get_health_status(
  request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_html_response(
    ok,
    "<h1>Health Status OK</h1><p>Anonymous wildcard matched: "
      <> request.path
      <> "</p>",
  )
}

/// Extension pattern: /css/*.css
/// Anonymous extension pattern, extract from path
///
/// ```gleam
/// import controllers/static_controller.{handle_css_only}
///
/// pub fn handle_request(request, context, services) {
///   handle_css_only(request, context, services)
/// }
/// ```
pub fn handle_css_only(
  request: Request,
  context: EmptyContext,
  services: EmptyServices,
) -> Response {
  // Extract filename from /css/filename.css
  let filename = replace(request.path, "/css/", "")

  serve(
    request: request,
    context: context,
    services: services,
    root: "./public",
    filepath: filename,
    config: default_config(),
  )
}

/// Brace expansion: /images/*.{jpg,png,gif,svg}
/// Anonymous extension pattern, extract from path
///
/// ```gleam
/// import controllers/static_controller.{handle_image_file}
///
/// pub fn handle_request(request, context, services) {
///   handle_image_file(request, context, services)
/// }
/// ```
pub fn handle_image_file(
  request: Request,
  context: EmptyContext,
  services: EmptyServices,
) -> Response {
  // Extract filename from /images/filename.ext
  let filename = replace(request.path, "/images/", "")

  serve(
    request: request,
    context: context,
    services: services,
    root: "./public/images",
    filepath: filename,
    config: default_config(),
  )
}

/// Multi-wildcard + extension: /photos/**/*.{jpg,png}
/// Anonymous patterns, extract from path
///
/// ```gleam
/// import controllers/static_controller.{handle_photo}
///
/// pub fn handle_request(request, context, services) {
///   handle_photo(request, context, services)
/// }
/// ```
pub fn handle_photo(
  request: Request,
  context: EmptyContext,
  services: EmptyServices,
) -> Response {
  // Extract path from /photos/path/to/file.ext
  let filepath = replace(request.path, "/photos/", "")

  serve(
    request: request,
    context: context,
    services: services,
    root: "./public/images",
    filepath: filepath,
    config: default_config(),
  )
}

/// Serve with custom 404
///
/// ```gleam
/// import controllers/static_controller.{handle_with_custom_404}
///
/// pub fn handle_request(request, context, services) {
///   handle_with_custom_404(request, context, services)
/// }
/// ```
pub fn handle_with_custom_404(
  request: Request,
  context: EmptyContext,
  services: EmptyServices,
) -> Response {
  case get_param(request, "filepath") {
    Ok(param) ->
      serve(
        request: request,
        context: context,
        services: services,
        root: "./public",
        filepath: param.raw,
        config: default_config()
          |> set_custom_404(fn(_request, _context, _svc) {
            create_html_response(
              not_found,
              "<h1>Custom 404</h1><p>The requested file does not exist.</p>",
            )
          }),
      )
    Error(failure) ->
      create_html_response(
        bad_request,
        "<h1>Error</h1><p>" <> get_error_message(failure) <> "</p>",
      )
  }
}
