import dream/context.{AppContext}
import dream/http/request.{Get}
import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import fixtures/request.{create_request} as _
import snippets/testing_guide_users_controller.{index}

pub fn tests() -> TestSuite {
  describe("the users page", [
    group("listing users", [
      it("answers a request for the list", fn() {
        // Arrange
        let request = create_request(Get, "/users")
        let context = AppContext("test-id")

        // Act
        let actual_value = index(request, context, EmptyServices).status

        // Assert
        actual_value
        |> should()
        |> be_equal(200)
        |> or_fail_with("Should return 200")
      }),
    ]),
  ])
}
