import dream/http/error.{BadRequest, NotFound, error_to_status_code}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{after_each, before_each, describe, it}

pub fn tests() -> TestSuite {
  describe("tests with setup", [
    before_each(fn() {
      // Runs before each test
      Ok(Nil)
    }),
    after_each(fn() {
      // Runs after each test
      Ok(Nil)
    }),
    it("answers a missing resource with 404", fn() {
      // Act
      let actual_value = error_to_status_code(NotFound("User not found"))

      // Assert
      actual_value
      |> should()
      |> be_equal(404)
      |> or_fail_with("Expected 404")
    }),
    it("answers a bad request with 400", fn() {
      // Act
      let actual_value =
        error_to_status_code(BadRequest("Invalid email format"))

      // Assert
      actual_value
      |> should()
      |> be_equal(400)
      |> or_fail_with("Expected 400")
    }),
  ])
}
