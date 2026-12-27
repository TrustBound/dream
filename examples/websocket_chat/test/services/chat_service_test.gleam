//// Contracts for services/chat_service.

import dream/services/broadcaster.{count_subscribers, subscribe}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services/chat_service.{init_chat_pubsub}

pub fn tests() -> TestSuite {
  describe("services/chat_service", [
    it("A new subscription is counted immediately", fn() {
      // Arrange
      let bus = init_chat_pubsub()
      let _channel = subscribe(bus)

      // Act
      let actual = count_subscribers(bus)

      // Assert
      actual
      |> should()
      |> be_equal(Ok(1))
      |> or_fail_with("Expected A new subscription is counted immediately")
    }),
  ])
}
