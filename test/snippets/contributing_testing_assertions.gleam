//// Assertions in dream_test. Shown in docs/contributing/testing.md.

import dream/http/error.{NotFound, error_to_status_code}
import dream/http/params.{require_int}
import dream/http/request.{Get}
import dream_test/matchers.{
  be_empty, be_equal, be_error, be_false, be_none, be_ok, be_some, be_true,
  contain, contain_string, or_fail_with, should,
}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import fixtures/request.{create_request_with_params} as _
import gleam/int.{is_even, parse}
import gleam/option.{Some, from_result}

pub fn tests() -> TestSuite {
  describe("assertions", [
    it("checks one value", fn() {
      // All assertions follow the pattern:
      // value |> should() |> matcher() |> or_fail_with("message")

      // Act
      let actual_value = error_to_status_code(NotFound("User not found"))

      // Assert
      actual_value
      |> should()
      |> be_equal(404)
      |> or_fail_with("Expected 404")
    }),
    it("checks a value inside a result", fn() {
      // Arrange
      let request =
        create_request_with_params(Get, "/users/42", [
          #("id", "42"),
        ])

      // Matchers can be chained:

      // Act
      let actual_value = require_int(request, "id")

      // Assert
      actual_value
      |> should()
      |> be_ok()
      |> be_equal(42)
      |> or_fail_with("Expected id 42")
    }),
    other_matcher_tests(),
  ])
}

fn other_matcher_tests() -> UnitNode {
  group("more checks", [
    it("sees an empty list", fn() {
      // Act
      let actual_value = []

      // Assert
      actual_value
      |> should()
      |> be_empty()
      |> or_fail_with("Expected an empty list")
    }),
    it("sees a failure", fn() {
      // Act
      let actual_value = parse("eighty")

      // Assert
      actual_value
      |> should()
      |> be_error()
      |> be_equal(Nil)
      |> or_fail_with("Expected Error(Nil)")
    }),
    it("sees a false fact", fn() {
      // Act
      let actual_value = is_even(3)

      // Assert
      actual_value
      |> should()
      |> be_false()
      |> or_fail_with("Expected False")
    }),
    it("sees a missing value", fn() {
      // Act
      let actual_value = from_result(parse("eighty"))

      // Assert
      actual_value
      |> should()
      |> be_none()
      |> or_fail_with("Expected None")
    }),
    it("sees a present value", fn() {
      // Act
      let actual_value = Some(8080)

      // Assert
      actual_value
      |> should()
      |> be_some()
      |> be_equal(8080)
      |> or_fail_with("Expected Some(8080)")
    }),
    it("sees a true fact", fn() {
      // Act
      let actual_value = is_even(4)

      // Assert
      actual_value
      |> should()
      |> be_true()
      |> or_fail_with("Expected True")
    }),
    it("finds an item in a list", fn() {
      // Act
      let actual_value = ["Ada", "Grace"]

      // Assert
      actual_value
      |> should()
      |> contain("Ada")
      |> or_fail_with("Expected the list to contain Ada")
    }),
    it("finds a word in a text", fn() {
      // Act
      let actual_value = "Hello, Ada!"

      // Assert
      actual_value
      |> should()
      |> contain_string("Ada")
      |> or_fail_with("Expected the text to contain Ada")
    }),
  ])
}
