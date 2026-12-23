//// Contracts for notes/search_controller.

import contract_request.{make_request}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import notes/search_controller.{search}
import notes/services.{opensearch_client, start_services, stop_services}

pub fn tests() -> TestSuite {
  describe("notes/search_controller", [
    it("An empty query is rejected before indexing", fn() {
      // Arrange
      let assert Ok(app) =
        start_services("contract_search", opensearch_client())
      let request = make_request(Get, "/")

      // Act
      let actual = {
        let code = search(request, EmptyContext, app).status
        stop_services(app)
        code
      }

      // Assert
      actual
      |> should()
      |> be_equal(400)
      |> or_fail_with("Expected An empty query is rejected before indexing")
    }),
  ])
}
