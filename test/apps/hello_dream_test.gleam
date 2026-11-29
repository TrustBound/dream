//// Tests for the snippets of the hello_dream app, run against its route table.

import dream/context.{EmptyContext}
import dream/dream
import dream/http/request.{Get}
import dream/router.{EmptyServices}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import matchers/extract_body_text.{extract_body_text}
import matchers/extract_response_status.{extract_response_status}
import snippets/hello_dream/routes.{create_app_router}

pub fn tests() -> UnitTest {
  describe("hello_dream", [
    it("GET / returns status 200", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")

      // Act
      let response =
        dream.route_request(
          create_app_router(),
          request,
          EmptyContext,
          EmptyServices,
        )

      // Assert
      response
      |> should()
      |> extract_response_status()
      |> equal(200)
      |> or_fail_with("GET / should return 200")
    }),
    it("GET / returns Hello, World!", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")

      // Act
      let response =
        dream.route_request(
          create_app_router(),
          request,
          EmptyContext,
          EmptyServices,
        )

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Hello, World!")
      |> or_fail_with("GET / should return 'Hello, World!'")
    }),
  ])
}
