import dream_test/matchers.{be_ok, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import snippets/testing_guide_user.{create_user}

pub fn tests() -> TestSuite {
  describe("signing up a user", [
    it("accepts a user with a name and an email address", fn() {
      // Act
      let actual_value = create_user("Alice", "alice@example.com")

      // Assert
      actual_value
      |> should()
      |> be_ok()
      |> or_fail_with("Should create user")
    }),
  ])
}
