//// Tests for the snippets of the user_pages app, run against its route table.

import dream/dream
import dream/http/request.{Get}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import matchers/extract_body_text.{extract_body_text}
import snippets/user_pages/context.{MyContext}
import snippets/user_pages/routes.{create_router}
import snippets/user_pages/services.{initialize_services}

pub fn tests() -> UnitTest {
  describe("user_pages", [
    it("router example answers GET /users/:id", fn() {
      // Arrange
      let request =
        test_request.create_request_with_params(Get, "/users/7", [#("id", "7")])

      // Act
      let response =
        dream.route_request(
          create_router(),
          request,
          MyContext(request_id: ""),
          initialize_services(),
        )

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("User 7")
      |> or_fail_with("GET /users/7 should return 'User 7'")
    }),
  ])
}
