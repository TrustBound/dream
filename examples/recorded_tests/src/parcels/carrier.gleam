//// The client of the carrier API: where is a parcel, and when does it
//// arrive. Each function takes the base request of the API as its first
//// parameter, so a test can give it a base request with a recorder.

import dream_http_client/client.{
  type ClientRequest, RequestError, ResponseError, path, send,
  transport_error_to_string,
}
import gleam/dynamic/decode.{field, success}
import gleam/int.{to_string}
import gleam/json.{parse_bits}
import gleam/result.{map_error}
import gleam/string.{inspect}

/// The tracking information returned by the carrier.
pub type Parcel {
  /// Build a parcel from its decoded fields.
  Parcel(code: String, status: String, eta: String)
}

/// A missing parcel or an unsuccessful carrier request.
pub type CarrierError {
  /// The carrier has no record for this tracking code.
  UnknownParcel(code: String)
  /// The carrier could not supply a usable response.
  CarrierFailed(reason: String)
}

/// The parcel with `code`, from `GET /v1/parcels/<code>`.
///
/// ```gleam
/// import parcels/carrier.{track}
///
/// pub fn preview(carrier) {
///   track(carrier, "PKG-42")
/// }
/// ```
pub fn track(
  carrier: ClientRequest,
  code: String,
) -> Result(Parcel, CarrierError) {
  case carrier |> path("/v1/parcels/" <> code) |> send() {
    Ok(response) -> parse_parcel(response.body)
    Error(ResponseError(response:)) if response.status == 404 ->
      Error(UnknownParcel(code))
    Error(ResponseError(response:)) ->
      Error(CarrierFailed("HTTP " <> to_string(response.status)))
    Error(RequestError(error:)) ->
      Error(CarrierFailed(transport_error_to_string(error)))
  }
}

fn parse_parcel(body: BitArray) -> Result(Parcel, CarrierError) {
  let decoder = {
    use code <- field("code", decode.string)
    use status <- field("status", decode.string)
    use eta <- field("eta", decode.string)
    success(Parcel(code:, status:, eta:))
  }
  parse_bits(body, decoder)
  |> map_error(fn(error) { CarrierFailed(inspect(error)) })
}
