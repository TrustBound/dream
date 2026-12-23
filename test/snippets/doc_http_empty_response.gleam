import dream/http/error.{get_error_message}
import dream/http/request.{type Request, get_int_param}
import dream/http/response.{
  type Response, create_empty_response, create_text_response,
}
import dream/http/status.{bad_request, no_content}

pub type Services {
  Services(delete_user: fn(Int) -> Nil)
}

pub fn delete_user(request: Request, _context, services: Services) -> Response {
  case get_int_param(request, "id") {
    Ok(user_id) -> {
      // After successful deletion, return 204 with no body
      services.delete_user(user_id)
      create_empty_response(no_content)
    }
    Error(reason) ->
      create_text_response(bad_request, get_error_message(reason))
  }
}
