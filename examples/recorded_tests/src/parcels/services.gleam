//// The services of the parcels app: the base request of the carrier API.

import dream_http_client/client.{
  type ClientRequest, add_header, host, new, scheme,
}
import envoy.{get}
import gleam/http.{Https}
import gleam/result.{replace_error, try}

/// The request handlers share the parcel tracking client.
pub type Services {
  /// Provide the parcel tracking client to the controllers.
  Services(carrier: ClientRequest)
}

/// The services of the running app: the carrier API at its real address,
/// with the token from the environment variable `CARRIER_TOKEN`.
///
/// ```gleam
/// import parcels/services.{initialize_services}
///
/// pub fn configure_application() {
///   initialize_services()
/// }
/// ```
pub fn initialize_services() -> Result(Services, String) {
  use token <- try(
    get("CARRIER_TOKEN")
    |> replace_error("Set CARRIER_TOKEN to the token of the carrier API"),
  )
  let carrier =
    new()
    |> scheme(Https)
    |> host("api.carrier.example")
    |> add_header("authorization", "Bearer " <> token)
  Ok(Services(carrier:))
}
