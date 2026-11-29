//// Tests for the snippets of the home_page app, run against its route table.

import dream/context.{EmptyContext}
import dream/dream
import dream/http/request.{Get}
import dream/router.{EmptyServices}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import matchers/extract_body_text.{extract_body_text}
import snippets/home_page/routes.{create_router}

pub fn tests() -> UnitTest {
  describe("home_page", [
    it("dream answers GET / with Hello, World!", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")

      // Act
      let response =
        dream.route_request(
          create_router(),
          request,
          EmptyContext,
          EmptyServices,
        )

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Hello, World!")
      |> or_fail_with("dream GET / should return Hello, World!")
    }),
  ])
}
