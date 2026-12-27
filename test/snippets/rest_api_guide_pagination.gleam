//// REST API guide: offset-based pagination
////
//// A products controller that reads `offset` and `limit` from the query
//// string, as shown in docs/guides/api-patterns.md.

import dream/context.{type AppContext}
import dream/http/api.{
  type Request, type Response, create_json_response, get_query_param,
  internal_server_error, ok,
}
import dream/http/error.{type Error, error_to_status_code}
import gleam/int.{parse, to_string as status_text}
import gleam/io.{println_error}
import gleam/json.{type Json, array, object, string, to_string}
import gleam/list.{drop, take}
import gleam/option.{type Option, None, Some, unwrap}

// services.gleam, models/product.gleam and views/product_view.gleam

pub type Product {
  Product(id: Int, name: String)
}

pub type Services {
  Services(products: List(Product))
}

// controllers/products_controller.gleam
pub fn index(
  request: Request,
  _context: AppContext,
  services: Services,
) -> Response {
  let offset =
    get_query_param(request.query, "offset")
    |> parse_optional_int
    |> unwrap(0)
  let limit =
    get_query_param(request.query, "limit")
    |> parse_optional_int
    |> unwrap(20)

  case list_paginated(services.products, offset, limit) {
    Ok(products) ->
      create_json_response(ok, to_json_with_pagination(products, offset, limit))
    Error(reason) -> {
      println_error(
        "Product query failed with status "
        <> status_text(error_to_status_code(reason)),
      )
      internal_error_response()
    }
  }
}

pub fn list_paginated(
  products: List(Product),
  offset: Int,
  limit: Int,
) -> Result(List(Product), Error) {
  // A real app reads one page of rows from its database here
  products
  |> drop(offset)
  |> take(limit)
  |> Ok
}

pub fn to_json_with_pagination(
  products: List(Product),
  offset: Int,
  limit: Int,
) -> String {
  object([
    #("data", array(products, product_to_json)),
    #("offset", json.int(offset)),
    #("limit", json.int(limit)),
  ])
  |> to_string
}

fn internal_error_response() -> Response {
  create_json_response(
    internal_server_error,
    "{\"error\": \"Internal server error\"}",
  )
}

fn parse_optional_int(value: Option(String)) -> Option(Int) {
  case value {
    Some(text) -> parse_int_string(text)
    None -> None
  }
}

fn parse_int_string(text: String) -> Option(Int) {
  case parse(text) {
    Ok(number) -> Some(number)
    Error(Nil) -> None
  }
}

fn product_to_json(product: Product) -> Json {
  object([
    #("id", json.int(product.id)),
    #("name", string(product.name)),
  ])
}
