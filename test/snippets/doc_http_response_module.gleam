import dream/http/response.{
  create_html_response, create_json_response, create_redirect_response,
  create_text_response,
}
import dream/http/status.{ok, see_other}
import gleam/json.{type Json, to_string}

// Text response
pub fn greeting() {
  create_text_response(ok, "Hello, World!")
}

// JSON response
pub fn user(user_json: Json) {
  create_json_response(ok, to_string(user_json))
}

// HTML response
pub fn welcome_page() {
  create_html_response(ok, "<h1>Welcome</h1>")
}

// Redirect
pub fn login_redirect() {
  create_redirect_response(see_other, "/login")
}
