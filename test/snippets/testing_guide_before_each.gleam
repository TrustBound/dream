import dream_test/matchers.{be_equal, be_ok, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{after_each, before_each, describe, it}
import gleam/string.{is_empty}

pub fn tests() -> TestSuite {
  describe("keeping records", [
    before_each(fn() {
      // Reset test state
      Ok(Nil)
    }),
    after_each(fn() {
      // Cleanup
      Ok(Nil)
    }),
    it("keeps a new record", fn() {
      // Act
      let actual_value = create_record("Alice")

      // Assert
      actual_value
      |> should()
      |> be_ok()
      |> or_fail_with("Should create record")
    }),
    it("keeps a change to a record", fn() {
      // Act
      let actual_value = update_record("Alice", "Alicia")

      // Assert
      actual_value
      |> should()
      |> be_equal(Ok("Alicia"))
      |> or_fail_with("Should update record")
    }),
  ])
}

pub fn create_record(name: String) -> Result(String, String) {
  case is_empty(name) {
    True -> Error("Name is required")
    False -> Ok(name)
  }
}

pub fn update_record(
  _old_name: String,
  new_name: String,
) -> Result(String, String) {
  create_record(new_name)
}
