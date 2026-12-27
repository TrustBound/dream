//// Contracts for news_service.

import dream_http_client/client.{get_path}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/http.{Http}
import news_service.{feed_request}

pub fn tests() -> TestSuite {
  describe("news_service", [
    it("The feed request keeps the configured API path", fn() {
      // Act
      let actual =
        get_path(feed_request(Http, "localhost", 3001, "/v2/headlines"))

      // Assert
      actual
      |> should()
      |> be_equal("/v2/headlines")
      |> or_fail_with("Expected The feed request keeps the configured API path")
    }),
  ])
}
