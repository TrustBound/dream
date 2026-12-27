//// Contracts for context_helpers.

import context.{context}
import context_helpers.{update_request_id}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("context_helpers", [
    it("A new identifier replaces the empty initial value", fn() {
      // Act
      let actual = update_request_id(context, "request-49").request_id

      // Assert
      actual
      |> should()
      |> be_equal("request-49")
      |> or_fail_with(
        "Expected A new identifier replaces the empty initial value",
      )
    }),
  ])
}
