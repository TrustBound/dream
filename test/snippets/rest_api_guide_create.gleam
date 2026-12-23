//// REST API guide: map errors to HTTP status codes
////
//// A create controller that turns each `Error` into a JSON response with
//// the matching status code, as shown in docs/guides/request-data.md.

import dream/context.{type AppContext}
import dream/http/api.{
  type Request, type Response, create_json_response, created,
}
import dream/http/error.{
  type Error, UnprocessableContent, error_to_status_code, get_error_message,
}
import dream/http/params.{require_json}
import gleam/json.{int, object, string, to_string}
import gleam/result
import snippets/rest_api_guide_validation.{
  type ProductData, decoder, validate_product_data,
}

// services.gleam, models/product.gleam and views/product_view.gleam

pub type Services {
  Services(next_product_id: Int)
}

pub type Product {
  Product(id: Int, name: String, price: Int, description: String)
}

pub fn create(
  request: Request,
  _context: AppContext,
  services: Services,
) -> Response {
  let result = {
    use data <- result.try(require_json(request, decoder()))
    use valid_data <- result.try(
      validate_product_data(data)
      |> result.map_error(UnprocessableContent),
    )
    create_product(services, valid_data)
  }

  case result {
    Ok(product) -> create_json_response(created, to_json(product))
    Error(create_error) -> error_to_response(create_error)
  }
}

fn create_product(
  services: Services,
  data: ProductData,
) -> Result(Product, Error) {
  // A real app saves the product to its database here
  Ok(Product(
    id: services.next_product_id,
    name: data.name,
    price: data.price,
    description: data.description,
  ))
}

fn error_to_response(create_error: Error) -> Response {
  create_json_response(
    error_to_status_code(create_error),
    error_json(get_error_message(create_error)),
  )
}

fn error_json(message: String) -> String {
  object([#("error", string(message))])
  |> to_string
}

fn to_json(product: Product) -> String {
  object([
    #("id", int(product.id)),
    #("name", string(product.name)),
    #("price", int(product.price)),
    #("description", string(product.description)),
  ])
  |> to_string
}
