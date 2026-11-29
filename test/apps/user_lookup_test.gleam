//// Tests for the snippets of the user_lookup app, run against its route table.

import dream/context.{EmptyContext}
import dream/dream
import dream/http/request.{Get}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import matchers/extract_body_text.{extract_body_text}
import matchers/extract_response_status.{extract_response_status}
import snippets/user_lookup/routes.{create_router}
import snippets/user_lookup/services.{initialize_services}

pub fn tests() -> UnitTest {
  describe("user_lookup", [
    it("dream show_user returns the user as JSON", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/users/1")

      // Act
      let response =
        dream.route_request(
          create_router(),
          request,
          EmptyContext,
          initialize_services(),
        )

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("{\"id\":1,\"name\":\"Ada\"}")
      |> or_fail_with("dream GET /users/1 should return Ada as JSON")
    }),
    it("dream show_user returns 404 for an unknown user", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/users/2")

      // Act
      let response =
        dream.route_request(
          create_router(),
          request,
          EmptyContext,
          initialize_services(),
        )

      // Assert
      response
      |> should()
      |> extract_response_status()
      |> equal(404)
      |> or_fail_with("dream GET /users/2 should return 404")
    }),
  ])
}
