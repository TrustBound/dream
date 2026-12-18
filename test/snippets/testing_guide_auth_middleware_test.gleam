import dream/context.{AppContext}
import dream/http/header.{Header}
import dream/http/request.{Get, Request}
import dream/http/response.{Response, Text}
import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import fixtures/request as test_request
import gleam/option
import snippets/testing_guide_auth_middleware as auth

fn success_handler(_request, _context, _services) {
  Response(200, Text("Success"), [], [], option.None)
}

pub fn tests() -> TestSuite {
  describe("protecting a page", [
    it("refuses a visitor who did not sign in", fn() {
      let request = test_request.create_request(Get, "/protected")
      let context = AppContext("test-id")

      auth.middleware(request, context, EmptyServices, success_handler).status
      |> should()
      |> be_equal(401)
      |> or_fail_with("Should reject without token")
    }),
    it("lets a signed-in user through", fn() {
      let request =
        Request(..test_request.create_request(Get, "/protected"), headers: [
          Header("Authorization", "Bearer valid"),
        ])
      let context = AppContext("test-id")

      auth.middleware(request, context, EmptyServices, success_handler).status
      |> should()
      |> be_equal(200)
      |> or_fail_with("Should pass with valid token")
    }),
  ])
}
