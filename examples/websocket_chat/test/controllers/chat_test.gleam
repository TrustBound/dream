//// Contracts for controllers/chat.

import contract_request.{make_request}
import controllers/chat.{handle_chat_upgrade}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/http/response.{Upgrade}
import dream_test/matchers.{be_true, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{initialize}

pub fn tests() -> TestSuite {
  describe("controllers/chat", [
    it("A chat request prepares a WebSocket upgrade", fn() {
      // Arrange
      let app = initialize()
      let request = make_request(Get, "/")

      // Act
      let actual =
        handle_chat_upgrade(request, EmptyContext, app).body |> is_upgrade

      // Assert
      actual
      |> should()
      |> be_true()
      |> or_fail_with("Expected A chat request prepares a WebSocket upgrade")
    }),
  ])
}

fn is_upgrade(body) -> Bool {
  case body {
    Upgrade(_) -> True
    _ -> False
  }
}
