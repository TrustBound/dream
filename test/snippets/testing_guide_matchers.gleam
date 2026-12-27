import dream/http/request.{get_query_param}
import dream_test/matchers.{
  be_empty, be_equal, be_error, be_false, be_none, be_ok, be_some, be_true,
  contain, contain_string, or_fail_with, should,
}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/int.{parse}
import gleam/list.{filter}
import gleam/string.{length, uppercase}

pub fn tests() -> TestSuite {
  describe("checking values", [
    // Equality
    it("sees two equal values", fn() {
      // Act
      let actual_value = length("Alice")

      // Assert
      actual_value
      |> should()
      |> be_equal(5)
      |> or_fail_with("Should have 5 letters")
    }),
    // Boolean
    it("sees a true fact", fn() {
      // Act
      let actual_value = string.is_empty("")

      // Assert
      actual_value
      |> should()
      |> be_true()
      |> or_fail_with("Should be empty")
    }),
    it("sees a false fact", fn() {
      // Act
      let actual_value = list.is_empty([1])

      // Assert
      actual_value
      |> should()
      |> be_false()
      |> or_fail_with("Should not be empty")
    }),
    // Options
    it("sees a present value", fn() {
      // Act
      let actual_value = get_query_param("page=2", "page")

      // Assert
      actual_value
      |> should()
      |> be_some()
      |> or_fail_with("Should find page")
    }),
    it("sees a missing value", fn() {
      // Act
      let actual_value = get_query_param("page=2", "sort")

      // Assert
      actual_value
      |> should()
      |> be_none()
      |> or_fail_with("Should not find sort")
    }),
    // Results
    it("sees a success", fn() {
      // Act
      let actual_value = parse("42")

      // Assert
      actual_value
      |> should()
      |> be_ok()
      |> or_fail_with("Should parse 42")
    }),
    it("sees a failure", fn() {
      // Act
      let actual_value = parse("forty-two")

      // Assert
      actual_value
      |> should()
      |> be_error()
      |> or_fail_with("Should not parse words")
    }),
    // Collections
    it("finds an item in a list", fn() {
      // Act
      let actual_value = [1, 2, 3]

      // Assert
      actual_value
      |> should()
      |> contain(2)
      |> or_fail_with("Should contain 2")
    }),
    it("sees an empty list", fn() {
      // Act
      let actual_value = filter([1, 2, 3], fn(number) { number > 5 })

      // Assert
      actual_value
      |> should()
      |> be_empty()
      |> or_fail_with("Should find no numbers above 5")
    }),
    // Strings
    it("finds a word in a text", fn() {
      // Act
      let actual_value = uppercase("hello world")

      // Assert
      actual_value
      |> should()
      |> contain_string("WORLD")
      |> or_fail_with("Should contain WORLD")
    }),
  ])
}
