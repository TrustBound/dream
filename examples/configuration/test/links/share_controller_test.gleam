//// Contracts for links/share_controller.

import contract_request.{make_request}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/uri.{parse}
import links/configuration.{Configuration}
import links/services.{build_from_configuration}
import links/share_controller.{share}
import links/signing_key.{new}

pub fn tests() -> TestSuite {
  describe("links/share_controller", [
    it("The share route rejects an absent item identifier", fn() {
      // Arrange
      let assert Ok(url) = parse("https://links.example")
      let assert Ok(key) =
        new("test-only-signing-key-with-at-least-thirty-two-characters")
      let app = build_from_configuration(Configuration(3000, url, key))
      let request = make_request(Get, "/")

      // Act
      let actual = share(request, EmptyContext, app).status

      // Assert
      actual
      |> should()
      |> be_equal(400)
      |> or_fail_with(
        "Expected The share route rejects an absent item identifier",
      )
    }),
  ])
}
