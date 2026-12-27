//// Test standards: good and bad examples. Shown in
//// docs/contributing/testing.md.

import dream/context.{type AppContext}
import dream/http/error.{type Error, get_error_message}
import dream/http/params.{require_int}
import dream/http/request.{type Request, Get}
import dream/http/response.{
  type Response, type ResponseBody, Text, create_text_response,
}
import dream/router.{type EmptyServices, type Router, find_route, route, router}
import dream_test/matchers.{be_equal, be_some, or_fail_with, should}
import dream_test/types.{
  type MatchResult, AssertionFailure, AssertionOk, CustomMatcherFailure,
  MatchFailed, MatchOk,
}
import dream_test/unit.{type UnitNode, group, it}
import fixtures/handler.{id_param_handler, test_handler}
import fixtures/request.{create_request} as _
import gleam/int.{to_string}
import gleam/option.{Some}
import matchers/extract_route_params.{extract_route_params}

// ✅ Good - focused tests
pub fn focused_tests() -> UnitNode {
  group("finding a route", [
    it("finds the route of an exact path", fn() {
      // Arrange
      let request = create_request(Get, "/users")

      // Act
      let actual_value = find_route(create_user_router(), request)

      // Assert
      actual_value
      |> should()
      |> be_some()
      |> or_fail_with("Expected a route for /users")
    }),
    it("reads the parameters of a path", fn() {
      // Arrange
      let request = create_request(Get, "/users/42")

      // Act
      let actual_value = find_route(create_user_router(), request)

      // Assert
      actual_value
      |> should()
      |> be_some()
      |> extract_route_params()
      |> be_equal([#("id", "42")])
      |> or_fail_with("Expected the id param")
    }),
  ])
}

// ❌ Bad - multiple assertions
pub fn unfocused_test() -> UnitNode {
  it("finds a route and reads its parameters", fn() {
    // Arrange
    // Two things being tested
    let request = create_request(Get, "/users/42")
    let route_found =
      find_route(create_user_router(), request)
      |> should()
      |> be_some()
      |> or_fail_with("Expected a route for /users/42")

    // Act
    let params_extracted =
      find_route(create_user_router(), request)
      |> should()
      |> be_some()
      |> extract_route_params()
      |> be_equal([#("id", "42")])
      |> or_fail_with("Expected the id param")

    // Assert
    case route_found {
      Ok(AssertionOk) -> params_extracted
      _failure -> route_found
    }
  })
}

// ✅ Good
pub fn extract_body_text(result: MatchResult(Response)) -> MatchResult(String) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(response) -> extract_from_body(response.body)
  }
}

/// Preserve the reason so a missing parameter cannot masquerade as a user.
pub fn get_user_id(request: Request) -> Result(Int, Error) {
  require_int(request, "id")
}

// ✅ Good
pub fn show_user(request: Request) -> Response {
  case require_int(request, "id") {
    Ok(id) -> create_text_response(200, "User " <> to_string(id))
    Error(reason) -> create_text_response(400, get_error_message(reason))
  }
}

fn extract_from_body(body: ResponseBody) -> MatchResult(String) {
  case body {
    Text(text) -> MatchOk(text)
    _non_text_body -> non_text_body_failure()
  }
}

fn create_user_router() -> Router(AppContext, EmptyServices) {
  router()
  |> route(
    method: Get,
    path: "/users",
    controller: test_handler,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/users/:id",
    controller: id_param_handler,
    middleware: [],
  )
}

fn non_text_body_failure() -> MatchResult(String) {
  MatchFailed(AssertionFailure(
    operator: "extract_body_text",
    message: "Expected Text body",
    payload: Some(CustomMatcherFailure(
      actual: "Non-text body type",
      description: "Body is not Text",
    )),
  ))
}
