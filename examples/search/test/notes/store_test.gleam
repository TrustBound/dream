//// Contracts for notes/store.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import notes/store.{Draft, Note, create, start, stop}

pub fn tests() -> TestSuite {
  describe("notes/store", [
    it("The first note retains both fields and gets an identifier", fn() {
      // Arrange
      let assert Ok(store) = start()

      // Act
      let actual = {
        let result = create(store, Draft("List", "Milk"))
        stop(store)
        result
      }

      // Assert
      actual
      |> should()
      |> be_equal(Ok(Note(1, "List", "Milk")))
      |> or_fail_with(
        "Expected The first note retains both fields and gets an identifier",
      )
    }),
  ])
}
