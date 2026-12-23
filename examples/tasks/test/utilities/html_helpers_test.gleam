//// Contracts for utilities/html_helpers.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import utilities/html_helpers.{create_htmx_attribute}

pub fn tests() -> TestSuite {
  describe("utilities/html_helpers", [
    it("HTMX requests carry the verb and quoted target", fn() {
      // Act
      let actual = create_htmx_attribute("post", "/tasks")

      // Assert
      actual
      |> should()
      |> be_equal("hx-post=\"/tasks\"")
      |> or_fail_with("Expected HTMX requests carry the verb and quoted target")
    }),
  ])
}
