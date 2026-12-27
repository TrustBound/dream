//// Contracts for lists/lists_controller.

import contract_request.{make_request}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream_postgres/recorder.{Playback}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import lists/lists_controller.{show}
import recorded_queries/database_setup.{start_app, stop_app}

pub fn tests() -> TestSuite {
  describe("lists/lists_controller", [
    it("Missing list identifiers are rejected before querying", fn() {
      // Arrange
      let assert Ok(app) = start_app(Playback, "lists")
      let request = make_request(Get, "/")

      // Act
      let actual = {
        let outcome = show(request, EmptyContext, app.services).status
        let assert Ok(Nil) = stop_app(app)
        outcome
      }

      // Assert
      actual
      |> should()
      |> be_equal(400)
      |> or_fail_with(
        "Expected Missing list identifiers are rejected before querying",
      )
    }),
  ])
}
