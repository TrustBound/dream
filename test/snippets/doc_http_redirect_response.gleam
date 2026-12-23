import dream/http/response.{create_redirect_response}
import dream/http/status.{see_other}
import gleam/int.{to_string}

pub fn create_post(_request, _context, _services) {
  // After creating post, redirect to view it
  let post_id = 123
  create_redirect_response(see_other, "/posts/" <> to_string(post_id))
}
