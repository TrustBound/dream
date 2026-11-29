//// Tests for the snippets of the design_principles_explicit app, run against its route table.

import dream/context.{EmptyContext}
import dream/dream
import dream/http/request.{Get}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import matchers/extract_body_text.{extract_body_text}
import snippets/design_principles_explicit/routes.{create_router}
import snippets/design_principles_explicit/services.{
  Services, initialize_services,
}

pub fn tests() -> UnitTest {
  describe("design_principles_explicit", [
    it("the explicit services hold the database URL", fn() {
      // Arrange
      let expected = Services(database_url: "postgres://localhost/app")

      // Act
      let services = initialize_services()

      // Assert
      services
      |> should()
      |> equal(expected)
      |> or_fail_with("services should hold the database URL")
    }),
    it("the explicit router answers GET /", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")
      let services = initialize_services()

      // Act
      let response =
        dream.route_request(create_router(), request, EmptyContext, services)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Home")
      |> or_fail_with("GET / should return Home")
    }),
  ])
}
