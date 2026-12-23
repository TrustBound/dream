//// Tests for dream/http/status module.

import dream/http/status.{
  bad_request, conflict, created, internal_server_error, not_found, ok,
}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}

pub fn tests() -> TestSuite {
  describe("status", [
    group("ok", [
      it("equals 200", fn() {
        // Arrange
        let expected = 200

        // Act
        let result = ok

        // Assert
        result
        |> should()
        |> be_equal(expected)
        |> or_fail_with("status.ok should equal 200")
      }),
    ]),
    group("created", [
      it("equals 201", fn() {
        // Arrange
        let expected = 201

        // Act
        let result = created

        // Assert
        result
        |> should()
        |> be_equal(expected)
        |> or_fail_with("status.created should equal 201")
      }),
    ]),
    group("bad_request", [
      it("equals 400", fn() {
        // Arrange
        let expected = 400

        // Act
        let result = bad_request

        // Assert
        result
        |> should()
        |> be_equal(expected)
        |> or_fail_with("status.bad_request should equal 400")
      }),
    ]),
    group("not_found", [
      it("equals 404", fn() {
        // Arrange
        let expected = 404

        // Act
        let result = not_found

        // Assert
        result
        |> should()
        |> be_equal(expected)
        |> or_fail_with("status.not_found should equal 404")
      }),
    ]),
    group("conflict", [
      it("equals 409", fn() {
        // Arrange
        let expected = 409

        // Act
        let result = conflict

        // Assert
        result
        |> should()
        |> be_equal(expected)
        |> or_fail_with("status.conflict should equal 409")
      }),
    ]),
    group("internal_server_error", [
      it("equals 500", fn() {
        // Arrange
        let expected = 500

        // Act
        let result = internal_server_error

        // Assert
        result
        |> should()
        |> be_equal(expected)
        |> or_fail_with("status.internal_server_error should equal 500")
      }),
    ]),
  ])
}
