import dream_test/matchers.{be_error, be_ok, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import snippets/testing_guide_user as user

pub fn tests() -> TestSuite {
  describe("a user", [
    group("checking an email address", [
      it("accepts a complete address", fn() {
        user.validate_email("alice@example.com")
        |> should()
        |> be_ok()
        |> or_fail_with("Should accept valid email")
      }),
      it("refuses an empty address", fn() {
        user.validate_email("")
        |> should()
        |> be_error()
        |> or_fail_with("Should reject empty email")
      }),
    ]),
  ])
}
