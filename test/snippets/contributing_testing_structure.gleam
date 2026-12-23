import dream/http/error.{InternalServerError, error_to_status_code}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}

pub fn tests() -> TestSuite {
  describe("answering an error", [
    group("choosing a status code", [
      it("answers a server failure with 500", fn() {
        // Arrange
        let database_error = InternalServerError("Database connection failed")

        // Act
        let result = error_to_status_code(database_error)

        // Assert
        result
        |> should()
        |> be_equal(500)
        |> or_fail_with("Expected 500")
      }),
    ]),
  ])
}
