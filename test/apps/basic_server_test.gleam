//// Tests for the snippets of the basic_server app, run against its route table.

import dream/dream
import dream/http/request.{Get}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import matchers/extract_body_text.{extract_body_text}
import snippets/basic_server/routes.{my_router}

pub fn tests() -> UnitTest {
  describe("basic_server", [
    it("new simple router answers GET /", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")

      // Act
      let response = dream.route_request(my_router(), request, Nil, Nil)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Hello from Dream")
      |> or_fail_with("GET / should return 'Hello from Dream'")
    }),
  ])
}
