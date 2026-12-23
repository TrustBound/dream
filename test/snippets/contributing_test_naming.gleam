//// Test naming: describe the function, name each test for its result and
//// condition. Shown in docs/contributing/contributing.md.

import dream/http/error.{
  BadRequest, InternalServerError, NotFound, error_to_status_code,
  get_error_message,
}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}

pub fn tests() -> TestSuite {
  describe("answering an error", [to_status_code_tests(), message_tests()])
}

fn to_status_code_tests() -> UnitNode {
  group("choosing a status code", [
    it("answers a missing resource with 404", fn() {
      // Act
      let actual_value = error_to_status_code(NotFound("User not found"))

      // Assert
      actual_value
      |> should()
      |> be_equal(404)
      |> or_fail_with("Expected 404")
    }),
  ])
}

fn message_tests() -> UnitNode {
  group("telling the client what went wrong", [
    it("keeps the reason of a bad request", fn() {
      // Act
      let actual_value = get_error_message(BadRequest("Invalid email format"))

      // Assert
      actual_value
      |> should()
      |> be_equal("Invalid email format")
      |> or_fail_with("Expected the BadRequest message")
    }),
    it("keeps the reason of a server failure", fn() {
      // Act
      let actual_value =
        get_error_message(InternalServerError("Database connection failed"))

      // Assert
      actual_value
      |> should()
      |> be_equal("Database connection failed")
      |> or_fail_with("Expected the InternalServerError message")
    }),
  ])
}
