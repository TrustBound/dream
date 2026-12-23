//// GET /parcels/:code: the parcel as JSON, from the carrier API in
//// services.

import dream/context.{type EmptyContext}
import dream/http/api.{type Request, type Response, require_string}
import dream/http/error.{error_to_status_code}
import dream/http/response.{create_json_response, create_text_response}
import dream/http/status.{not_found, ok}
import gleam/json.{object, string, to_string}
import parcels/carrier.{type Parcel, CarrierFailed, UnknownParcel, track}
import parcels/services.{type Services}

const bad_gateway = 502

/// Request the parcel status from the carrier for the supplied tracking code.
///
/// ```gleam
/// import parcels/parcels_controller.{show}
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
  case require_string(request, "code") {
    Error(reason) ->
      create_json_response(
        error_to_status_code(reason),
        format_error_json("No parcel code"),
      )
    Ok(code) -> get_tracking_response(services, code)
  }
}

fn format_parcel_json(parcel: Parcel) -> String {
  object([
    #("code", string(parcel.code)),
    #("status", string(parcel.status)),
    #("eta", string(parcel.eta)),
  ])
  |> to_string
}

fn format_error_json(message: String) -> String {
  object([#("error", string(message))]) |> to_string
}

fn get_tracking_response(services: Services, code) {
  case track(services.carrier, code) {
    Ok(parcel) -> create_json_response(ok, format_parcel_json(parcel))
    Error(UnknownParcel(code:)) ->
      create_json_response(not_found, format_error_json("No parcel " <> code))
    // The body names the cause, so a failed test shows it
    Error(CarrierFailed(reason:)) ->
      create_text_response(bad_gateway, "The carrier API failed:\n" <> reason)
  }
}
