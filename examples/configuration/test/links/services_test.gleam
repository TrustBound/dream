//// Contracts for links/services.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/uri.{parse}
import links/configuration.{Configuration}
import links/services.{build_from_configuration}
import links/signing_key.{new}

pub fn tests() -> TestSuite {
  describe("links/services", [
    it("The configured site URL survives initialization", fn() {
      // Arrange
      let assert Ok(url) = parse("https://links.example")
      let assert Ok(key) =
        new("test-only-signing-key-with-at-least-thirty-two-characters")
      let app = build_from_configuration(Configuration(3000, url, key))

      // Act
      let actual = app.site_url

      // Assert
      actual
      |> should()
      |> be_equal(url)
      |> or_fail_with(
        "Expected The configured site URL survives initialization",
      )
    }),
  ])
}
