//// Tests for the snippets of the local_only app, run against its route table.

import dream/dream
import dream/http/request.{Get}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import matchers/extract_body_text.{extract_body_text}
import snippets/local_only/routes.{my_router}
import snippets/local_only/services.{my_services}

pub fn tests() -> UnitTest {
  describe("local_only", [
    it("bind example router answers GET /", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")

      // Act
      let response =
        dream.route_request(my_router(), request, Nil, my_services())

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Hello from localhost")
      |> or_fail_with("GET / should return 'Hello from localhost'")
    }),
  ])
}
