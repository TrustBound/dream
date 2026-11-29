//// Tests for the snippets of the context_and_services app, run against its route table.

import dream/dream
import dream/http/request.{Get}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import gleam/option.{None}
import matchers/extract_body_text.{extract_body_text}
import snippets/context_and_services/context.{MyContext}
import snippets/context_and_services/routes.{my_router}
import snippets/context_and_services/services.{my_services}

pub fn tests() -> UnitTest {
  describe("context_and_services", [
    it("new with context router answers with the services greeting", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")
      let context = MyContext(request_id: "", user: None)

      // Act
      let response =
        dream.route_request(my_router(), request, context, my_services())

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Hello from Dream")
      |> or_fail_with("GET / should return 'Hello from Dream'")
    }),
  ])
}
