//// Streaming quick reference: Download/Export CSV (Egress)
////
//// A controller that streams products as CSV rows, as shown in
//// the Recipes section of docs/reference/streaming-api.md.

import dream/http/request.{type Request}
import dream/http/response.{
  type Response, create_stream_response, create_text_response,
}
import dream/http/status.{internal_server_error, ok}
import gleam/bit_array.{from_string}
import gleam/float
import gleam/int
import gleam/io.{println_error}
import gleam/yielder.{type Yielder, from_list, map, prepend}

pub type Product {
  Product(id: Int, name: String, price: Float)
}

pub type Services {
  Services(list_products: fn() -> Result(List(Product), String))
}

pub fn export_csv(_request: Request, _context, services: Services) -> Response {
  case services.list_products() {
    Ok(products) -> {
      let csv_stream = products_to_csv_stream(products)
      create_stream_response(ok, csv_stream, "text/csv")
    }
    Error(reason) -> {
      println_error("Service request failed. " <> reason)

      create_text_response(internal_server_error, "Could not load products")
    }
  }
}

fn products_to_csv_stream(products: List(Product)) -> Yielder(BitArray) {
  from_list(products)
  |> map(product_to_csv_row)
  |> prepend("id,name,price\n")
  |> map(from_string)
}

fn product_to_csv_row(product: Product) -> String {
  int.to_string(product.id)
  <> ","
  <> product.name
  <> ","
  <> float.to_string(product.price)
  <> "\n"
}
