//// Contracts for notes/search_index.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import notes/search_index.{require_index}
import notes/services.{opensearch_client}

pub fn tests() -> TestSuite {
  describe("notes/search_index", [
    it("An existing index can be required again", fn() {
      // Arrange
      let client = opensearch_client()
      let assert Ok(Nil) = require_index("notes", client)

      // Act
      let actual = require_index("notes", client)

      // Assert
      actual
      |> should()
      |> be_equal(Ok(Nil))
      |> or_fail_with("Expected An existing index can be required again")
    }),
  ])
}
