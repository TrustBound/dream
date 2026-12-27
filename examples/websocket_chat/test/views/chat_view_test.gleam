//// Contracts for views/chat_view.

import dream_test/matchers.{contain_string, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import views/chat_view.{render_page}

pub fn tests() -> TestSuite {
  describe("views/chat_view", [
    it("The chat starts disconnected", fn() {
      // Act
      let actual = render_page()

      // Assert
      actual
      |> should()
      |> contain_string("Disconnected")
      |> or_fail_with("Expected The chat starts disconnected")
    }),
  ])
}
