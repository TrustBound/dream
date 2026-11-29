//// Tests for the snippets of the shared_services app, run against its route table.

import dream/dream
import dream/http/request.{Get}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import matchers/extract_body_text.{extract_body_text}
import snippets/shared_services/routes.{my_router}
import snippets/shared_services/services.{initialize_services}

pub fn tests() -> UnitTest {
  describe("shared_services", [
    it("services are available to controllers", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")

      // Act
      let response =
        dream.route_request(my_router(), request, Nil, initialize_services())

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("postgres://localhost/app")
      |> or_fail_with("GET / should return the database URL")
    }),
  ])
}
