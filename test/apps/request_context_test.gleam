//// Tests for the snippets of the request_context app, run against its route table.

import dream/dream
import dream/http/request.{Get}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import gleam/option.{Some}
import matchers/extract_body_text.{extract_body_text}
import snippets/request_context/context.{MyContext, User}
import snippets/request_context/routes.{my_router}
import snippets/request_context/services.{my_services}

pub fn tests() -> UnitTest {
  describe("request_context", [
    it("context router greets the user in the context", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")
      let context = MyContext(request_id: "", user: Some(User(name: "Ada")))

      // Act
      let response =
        dream.route_request(my_router(), request, context, my_services())

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Hello, Ada")
      |> or_fail_with("GET / should return 'Hello, Ada'")
    }),
  ])
}
