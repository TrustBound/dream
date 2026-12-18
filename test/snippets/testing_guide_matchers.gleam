import dream/http/request.{get_query_param}
import dream_test/matchers.{
  be_empty, be_equal, be_error, be_false, be_none, be_ok, be_some, be_true,
  contain, contain_string, or_fail_with, should,
}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/int
import gleam/list
import gleam/string

pub fn tests() -> TestSuite {
  describe("checking values", [
    // Equality
    it("sees two equal values", fn() {
      string.length("Alice")
      |> should()
      |> be_equal(5)
      |> or_fail_with("Should have 5 letters")
    }),
    // Boolean
    it("sees a true fact", fn() {
      string.is_empty("")
      |> should()
      |> be_true()
      |> or_fail_with("Should be empty")
    }),
    it("sees a false fact", fn() {
      list.is_empty([1])
      |> should()
      |> be_false()
      |> or_fail_with("Should not be empty")
    }),
    // Options
    it("sees a present value", fn() {
      get_query_param("page=2", "page")
      |> should()
      |> be_some()
      |> or_fail_with("Should find page")
    }),
    it("sees a missing value", fn() {
      get_query_param("page=2", "sort")
      |> should()
      |> be_none()
      |> or_fail_with("Should not find sort")
    }),
    // Results
    it("sees a success", fn() {
      int.parse("42")
      |> should()
      |> be_ok()
      |> or_fail_with("Should parse 42")
    }),
    it("sees a failure", fn() {
      int.parse("forty-two")
      |> should()
      |> be_error()
      |> or_fail_with("Should not parse words")
    }),
    // Collections
    it("finds an item in a list", fn() {
      [1, 2, 3]
      |> should()
      |> contain(2)
      |> or_fail_with("Should contain 2")
    }),
    it("sees an empty list", fn() {
      list.filter([1, 2, 3], fn(number) { number > 5 })
      |> should()
      |> be_empty()
      |> or_fail_with("Should find no numbers above 5")
    }),
    // Strings
    it("finds a word in a text", fn() {
      string.uppercase("hello world")
      |> should()
      |> contain_string("WORLD")
      |> or_fail_with("Should contain WORLD")
    }),
  ])
}
