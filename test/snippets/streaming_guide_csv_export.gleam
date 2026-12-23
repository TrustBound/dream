//// Streaming guide: CSV Export Streaming
////
//// A controller that streams products as CSV rows, as shown in
//// docs/guides/streaming.md.

import dream/http/request.{type Request}
import dream/http/response.{
  type Response, create_stream_response, create_text_response,
}
import dream/http/status.{internal_server_error, ok}
import gleam/bit_array.{from_string}
import gleam/float
import gleam/int
import gleam/result.{lazy_unwrap}
import gleam/yielder.{type Yielder, from_list, prepend}

pub type Product {
  Product(id: Int, name: String, price: Float, stock: Int)
}

pub type Services {
  Services(list_products: fn() -> Result(List(Product), String))
}

pub fn export_products(
  _request: Request,
  _context,
  services: Services,
) -> Response {
  services.list_products()
  |> result.map(products_to_csv_stream)
  |> result.map(create_csv_response)
  |> lazy_unwrap(create_error_response)
}

fn create_csv_response(stream: Yielder(BitArray)) -> Response {
  create_stream_response(ok, stream, "text/csv")
}

fn create_error_response() -> Response {
  create_text_response(internal_server_error, "Could not load products")
}

fn products_to_csv_stream(products: List(Product)) -> Yielder(BitArray) {
  from_list(products)
  |> yielder.map(product_to_csv_row)
  |> prepend("id,name,price,stock\n")
  |> yielder.map(from_string)
}

fn product_to_csv_row(product: Product) -> String {
  int.to_string(product.id)
  <> ","
  <> product.name
  <> ","
  <> float.to_string(product.price)
  <> ","
  <> int.to_string(product.stock)
  <> "\n"
}
