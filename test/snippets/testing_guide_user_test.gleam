import dream_test/matchers.{be_error, be_ok, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import snippets/testing_guide_user.{validate_email}

pub fn tests() -> TestSuite {
  describe("a user", [
    group("checking an email address", [
      it("accepts a complete address", fn() {
        // Act
        let actual_value = validate_email("alice@example.com")

        // Assert
        actual_value
        |> should()
        |> be_ok()
        |> or_fail_with("Should accept valid email")
      }),
      it("refuses an empty address", fn() {
        // Act
        let actual_value = validate_email("")

        // Assert
        actual_value
        |> should()
        |> be_error()
        |> or_fail_with("Should reject empty email")
      }),
    ]),
  ])
}
