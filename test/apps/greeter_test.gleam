//// Tests for the snippets of the greeter app, run against its route table.

import dream/dream
import dream/http/request.{Get}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import matchers/extract_body_text.{extract_body_text}
import snippets/greeter/routes.{create_router}
import snippets/greeter/services.{initialize_services}

pub fn tests() -> UnitTest {
  describe("greeter", [
    it("listen example router answers GET /", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")

      // Act
      let response =
        dream.route_request(
          create_router(),
          request,
          Nil,
          initialize_services(),
        )

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Hello from Dream")
      |> or_fail_with("GET / should return 'Hello from Dream'")
    }),
  ])
}
