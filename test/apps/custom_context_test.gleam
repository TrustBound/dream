//// Tests for the snippets of the custom_context app, run against its route table.

import dream/dream
import dream/http/request.{Get}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import gleam/option.{None}
import matchers/extract_body_text.{extract_body_text}
import snippets/custom_context/context.{MyContext, empty_session}
import snippets/custom_context/routes.{create_router}
import snippets/custom_context/services.{initialize_services}

pub fn tests() -> UnitTest {
  describe("custom_context", [
    it("custom context router greets the guest", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")
      let context =
        MyContext(request_id: "", user: None, session: empty_session())

      // Act
      let response =
        dream.route_request(
          create_router(),
          request,
          context,
          initialize_services(),
        )

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Hello, guest")
      |> or_fail_with("GET / should return 'Hello, guest'")
    }),
  ])
}
