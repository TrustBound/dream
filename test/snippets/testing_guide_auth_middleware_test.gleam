import dream/context.{AppContext}
import dream/http/header.{Header}
import dream/http/request.{Get, Request}
import dream/http/response.{Response, Text}
import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import fixtures/request.{create_request} as _
import gleam/option.{None}
import snippets/testing_guide_auth_middleware.{middleware}

pub fn tests() -> TestSuite {
  describe("protecting a page", [
    it("refuses a visitor who did not sign in", fn() {
      // Arrange
      let request = create_request(Get, "/protected")
      let context = AppContext("test-id")

      // Act
      let actual_value =
        middleware(request, context, EmptyServices, success_handler).status

      // Assert
      actual_value
      |> should()
      |> be_equal(401)
      |> or_fail_with("Should reject without token")
    }),
    it("lets a signed-in user through", fn() {
      // Arrange
      let request =
        Request(..create_request(Get, "/protected"), headers: [
          Header("Authorization", "Bearer valid"),
        ])
      let context = AppContext("test-id")

      // Act
      let actual_value =
        middleware(request, context, EmptyServices, success_handler).status

      // Assert
      actual_value
      |> should()
      |> be_equal(200)
      |> or_fail_with("Should pass with valid token")
    }),
  ])
}

fn success_handler(_request, _context, _services) {
  Response(200, Text("Success"), [], [], None)
}
