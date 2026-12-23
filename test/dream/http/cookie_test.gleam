//// Tests for dream/http/cookie module.

import dream/http/cookie.{
  create_cookie, create_secure_cookie, get_cookie_name, get_cookie_value,
  get_cookie_value_by_name,
}
import dream_test/matchers.{be_equal, be_some, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}

pub fn tests() -> TestSuite {
  describe("cookie", [
    group("create_cookie", [
      it("creates cookie with correct name", fn() {
        // Arrange
        let name = "theme"
        let value = "dark"

        // Act
        let cookie = create_cookie(name, value)

        // Assert
        cookie
        |> get_cookie_name()
        |> should()
        |> be_equal(name)
        |> or_fail_with("Cookie name should be 'theme'")
      }),
      it("creates cookie with correct value", fn() {
        // Arrange
        let name = "theme"
        let value = "dark"

        // Act
        let cookie = create_cookie(name, value)

        // Assert
        cookie
        |> get_cookie_value()
        |> should()
        |> be_equal(value)
        |> or_fail_with("Cookie value should be 'dark'")
      }),
    ]),
    group("create_secure_cookie", [
      it("creates cookie that can be retrieved by name", fn() {
        // Arrange
        let cookie = create_secure_cookie("session", "token123")

        // Act
        let result = get_cookie_value_by_name([cookie], "session")

        // Assert
        result
        |> should()
        |> be_some()
        |> be_equal("token123")
        |> or_fail_with("Secure cookie should have value 'token123'")
      }),
    ]),
  ])
}
