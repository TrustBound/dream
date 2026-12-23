//// Contracts for parcels/parcels_controller.

import contract_request.{make_request}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream_http_client/recorder.{Playback}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import parcels/parcels_controller.{show}
import recorded_http/carrier_setup.{carrier_port, start_app, stop_app}

pub fn tests() -> TestSuite {
  describe("parcels/parcels_controller", [
    it("Missing tracking codes are rejected before a carrier call", fn() {
      // Arrange
      let assert Ok(app) = start_app(Playback, carrier_port)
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
        "Expected Missing tracking codes are rejected before a carrier call",
      )
    }),
  ])
}
