//// Contracts for links/signing_key.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import links/signing_key.{TooShort, new}

pub fn tests() -> TestSuite {
  describe("links/signing_key", [
    it("Short keys report their length without echoing the key", fn() {
      // Act
      let actual = new("short")

      // Assert
      actual
      |> should()
      |> be_equal(Error(TooShort(5)))
      |> or_fail_with(
        "Expected Short keys report their length without echoing the key",
      )
    }),
  ])
}
