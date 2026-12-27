//// Contracts for controllers/news_controller.

import contract_request.{make_request}
import controllers/news_controller.{headlines}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import fake_news_service.{answers_port, feed, start, stop}
import services.{Services}

pub fn tests() -> TestSuite {
  describe("controllers/news_controller", [
    it("The headlines endpoint accepts the local feed", fn() {
      // Arrange
      let assert Ok(fake) = start()
      let client = feed(answers_port, "/v2/headlines")
      let app = Services(headlines: client, live: client)
      let request = make_request(Get, "/headlines")

      // Act
      let actual = {
        let status = headlines(request, EmptyContext, app).status
        let assert Ok(Nil) = stop(fake)
        status
      }

      // Assert
      actual
      |> should()
      |> be_equal(200)
      |> or_fail_with("Expected The headlines endpoint accepts the local feed")
    }),
  ])
}
