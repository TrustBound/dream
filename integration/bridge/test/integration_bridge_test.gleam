//// Contracts for integration_bridge.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import integration_bridge.{request}

pub fn tests() -> TestSuite {
  describe("integration_bridge", [
    it("The bridge refuses a non HTTP URL before opening a socket", fn() {
      // Act
      let actual = request("GET", "ftp://example.org/file", [], "", "http1", "")

      // Assert
      actual
      |> should()
      |> be_equal(Error("Unsupported scheme: ftp"))
      |> or_fail_with(
        "Expected The bridge refuses a non HTTP URL before opening a socket",
      )
    }),
  ])
}
