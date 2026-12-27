//// The product routes: read a product through the cache, and change its
//// price.

import catalog.{type CatalogError, type Product, StoreFailed, UnknownProduct}
import clock.{read_time}
import dream/context.{type EmptyContext}
import dream/http/error.{error_to_status_code, get_error_message}
import dream/http/header.{add_header}
import dream/http/params.{require_string}
import dream/http/request.{type Request}
import dream/http/response.{
  type Response, Response, create_empty_response, create_text_response,
}
import dream/http/status.{
  bad_request, internal_server_error, no_content, not_found, ok,
}
import gleam/int.{parse, to_string}
import gleam/result.{map, map_error, replace_error, try}
import gleam/string.{trim}
import product_cache.{Hit, Miss, find_product, remove_product}
import services.{type Services}

/// `GET /products/:id`: the product, with an `x-cache` header that says
/// `hit` or `miss`
///
/// ```gleam
/// import products_controller.{show}
///
/// pub fn handle_request(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case require_string(request, "id") {
    Ok(id) -> handle_show_product(services, id)
    Error(problem) ->
      create_text_response(
        error_to_status_code(problem),
        get_error_message(problem),
      )
  }
}

/// `PUT /products/:id` with a price in cents as the body: changes the price
/// in the catalog, then removes the product from the cache
///
/// ```gleam
/// import products_controller.{update}
///
/// pub fn handle_request(request, context, services) {
///   update(request, context, services)
/// }
/// ```
pub fn update(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case get_price_change(request) {
    Ok(#(id, price_in_cents)) -> set_price(services, id, price_in_cents)
    Error(message) -> create_text_response(bad_request, message)
  }
}

fn handle_show_product(services: Services, id: String) -> Response {
  let now = read_time(services.clock)
  get_product_response(services, id, now)
}

fn get_price_change(request: Request) -> Result(#(String, Int), String) {
  use id <- try(require_string(request, "id") |> map_error(get_error_message))
  use body <- try(
    request.get_body_as_string(request)
    |> replace_error("The body is not text"),
  )
  use price_in_cents <- map(
    parse(trim(body))
    |> replace_error("The body must be a price in cents"),
  )
  #(id, price_in_cents)
}

fn set_price(services: Services, id: String, price_in_cents: Int) -> Response {
  let changed = {
    use _product <- try(catalog.set_price(services.catalog, id, price_in_cents))
    remove_product(services.cache, id)
  }
  case changed {
    Ok(Nil) -> create_empty_response(no_content)
    Error(problem) -> create_error_response(problem)
  }
}

fn create_product_response(product: Product, cache_result: String) -> Response {
  let response =
    create_text_response(
      ok,
      product.name <> ": " <> to_string(product.price_in_cents) <> " cents",
    )
  Response(
    ..response,
    headers: add_header(response.headers, "x-cache", cache_result),
  )
}

fn create_error_response(problem: CatalogError) -> Response {
  case problem {
    UnknownProduct(id:) -> create_text_response(not_found, "No product " <> id)
    StoreFailed(reason:) ->
      create_text_response(
        internal_server_error,
        "The product store failed: " <> reason,
      )
  }
}

fn get_product_response(services: Services, id: String, now) {
  case find_product(services.cache, services.catalog, id, now) {
    Ok(Hit(product)) -> create_product_response(product, "hit")
    Ok(Miss(product)) -> create_product_response(product, "miss")
    Error(problem) -> create_error_response(problem)
  }
}
