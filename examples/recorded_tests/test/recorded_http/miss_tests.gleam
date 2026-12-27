//// Two parcels tests with no recording, for the guide. They run only
//// from the output checks, which compare their report.

import dream_http_client/recorder.{Playback}
import dream_test/context.{setup}
import dream_test/suite.{type TestSuite}
import dream_test/unit_context.{describe, it}
import recorded_http/carrier_setup.{type App, start_app, stop_app}
import recorded_http/parcels_tests.{get, have_answer}

pub fn tests() -> TestSuite {
  describe(
    "Parcels",
    setup(fn() { start_app(Playback, 19_871) }, teardown: stop_app),
    [
      it("shows parcel PX-300", fn(app: App) {
        // Act
        let actual_value = get(app, "/parcels/PX-300")

        // Assert
        actual_value
        |> have_answer(
          200,
          "{\"code\":\"PX-300\",\"status\":\"in_transit\",\"eta\":\"2026-12-04\"}",
        )
      }),
      it("shows a parcel on its way from port 19871", fn(app: App) {
        // Act
        let actual_value = get(app, "/parcels/PX-100")

        // Assert
        actual_value
        |> have_answer(
          200,
          "{\"code\":\"PX-100\",\"status\":\"in_transit\",\"eta\":\"2026-12-02\"}",
        )
      }),
    ],
  )
}
