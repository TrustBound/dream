//// Contracts for parcels/carrier.

import dream_http_client/recorder.{Playback}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import parcels/carrier.{Parcel, track}
import recorded_http/carrier_setup.{carrier_port, start_app, stop_app}

pub fn tests() -> TestSuite {
  describe("parcels/carrier", [
    it("The carrier maps each recorded field to the tracked parcel", fn() {
      // Arrange
      let assert Ok(app) = start_app(Playback, carrier_port)

      // Act
      let actual = {
        let outcome = track(app.services.carrier, "PX-100")
        let assert Ok(Nil) = stop_app(app)
        outcome
      }

      // Assert
      actual
      |> should()
      |> be_equal(Ok(Parcel("PX-100", "in_transit", "2026-12-02")))
      |> or_fail_with(
        "Expected The carrier maps each recorded field to the tracked parcel",
      )
    }),
  ])
}
