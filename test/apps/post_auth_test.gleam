//// Tests for the snippets of the post_auth app, run against its route table.

import dream/dream
import dream/http/header.{Header}
import dream/http/request.{type Method, type Request, Get, Post, Request}
import dream/http/response.{type Response}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import gleam/option.{None}
import matchers/extract_body_text.{extract_body_text}
import matchers/extract_response_status.{extract_response_status}
import snippets/post_auth/context.{Context}
import snippets/post_auth/routes.{create_router}
import snippets/post_auth/services.{initialize_services}

pub fn tests() -> UnitTest {
  describe("post_auth", [
    it("dream serves the home page without a token", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")

      // Act
      let response = route_dream_middleware_request(request)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Welcome")
      |> or_fail_with("dream GET / should return Welcome")
    }),
    it("dream creates a post for a valid token", fn() {
      // Arrange
      let request =
        with_header(Post, "/posts", "Authorization", "Bearer secret-token")

      // Act
      let response = route_dream_middleware_request(request)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Post created by Ada")
      |> or_fail_with("dream POST /posts should create a post for Ada")
    }),
    it("dream refuses POST /posts without a token", fn() {
      // Arrange
      let request = test_request.create_request(Post, "/posts")

      // Act
      let response = route_dream_middleware_request(request)

      // Assert
      response
      |> should()
      |> extract_response_status()
      |> equal(401)
      |> or_fail_with("dream POST /posts without a token should return 401")
    }),
  ])
}

fn route_dream_middleware_request(request: Request) -> Response {
  dream.route_request(
    create_router(),
    request,
    Context(request_id: "", user: None),
    initialize_services(),
  )
}

fn with_header(
  method: Method,
  path: String,
  name: String,
  value: String,
) -> Request {
  Request(..test_request.create_request(method, path), headers: [
    Header(name: name, value: value),
  ])
}
