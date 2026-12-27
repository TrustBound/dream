//// Products controller demonstrating multi-format responses
////
//// Handles HTTP concerns: parsing, error mapping, response building.

import context.{type AppContext}
import dream/http/api.{type Request, type Response}
import dream/http/error.{type Error, BadRequest}
import dream/http/request.{type PathParam, get_param}
import dream/http/response.{
  create_html_response, create_json_response, create_stream_response,
  create_text_response,
}
import dream/http/status.{ok}
import gleam/option.{type Option, Some}
import gleam/result
import gleam/string.{ends_with}
import operations/product_operations.{find_products, get_product}
import services.{type Services}
import types/product.{type Product}
import utilities/response_helpers.{handle_error}
import views/products/view.{
  list_to_csv_stream, list_to_html, list_to_json, record_to_html, record_to_htmx,
  record_to_json, records_to_csv,
}

/// Show single product - supports .json, .htmx, .csv extensions
///
/// ```gleam
/// import controllers/products_controller.{show}
///
/// pub fn handle_request(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  request: Request,
  _context: AppContext,
  services: Services,
) -> Response {
  let result = {
    use param <- result.try(get_param(request, "id"))
    use id <- result.try(parse_int_param(param))
    let format = param.format
    let database = services.database.connection
    use product <- result.try(get_product(id, database))
    Ok(#(product, format))
  }

  case result {
    Ok(#(product, format)) -> respond_with_format(product, format)
    Error(failure) -> handle_error(failure)
  }
}

/// List products - demonstrates streaming for CSV
///
/// ```gleam
/// import controllers/products_controller.{index}
///
/// pub fn handle_request(request, context, services) {
///   index(request, context, services)
/// }
/// ```
pub fn index(
  request: Request,
  _context: AppContext,
  services: Services,
) -> Response {
  let result = {
    let database = services.database.connection
    find_products(database)
  }

  case result {
    Ok(products) -> respond_with_format_from_path(products, request.path)
    Error(failure) -> handle_error(failure)
  }
}

fn parse_int_param(param: PathParam) -> Result(Int, Error) {
  case param.as_int {
    Ok(i) -> Ok(i)
    Error(_) -> Error(BadRequest("id must be an integer"))
  }
}

fn respond_with_format(product: Product, format: Option(String)) -> Response {
  case format {
    Some("json") -> create_json_response(ok, record_to_json(product))
    Some("htmx") -> create_html_response(ok, record_to_htmx(product))
    Some("csv") -> create_text_response(ok, records_to_csv(product))
    _ -> create_html_response(ok, record_to_html(product))
  }
}

fn respond_with_format_from_path(
  products: List(Product),
  path: String,
) -> Response {
  case ends_with(path, ".json") {
    True -> create_json_response(ok, list_to_json(products))
    False -> respond_html_or_csv(products, path)
  }
}

fn respond_html_or_csv(products: List(Product), path: String) -> Response {
  case ends_with(path, ".csv") {
    True -> create_stream_response(ok, list_to_csv_stream(products), "text/csv")
    False -> create_html_response(ok, list_to_html(products))
  }
}
