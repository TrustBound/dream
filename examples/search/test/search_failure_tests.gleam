//// The status that the app answers for each OpenSearch error

import dream_opensearch/client.{
  InvalidResponseBody, InvalidUrl, NoRecording, Rejected, TimedOut, Unavailable,
}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import notes/search_failure.{status}

pub fn tests() -> TestSuite {
  describe("search_failure", [
    group("status", [
      it("returns 503 for Unavailable", fn() {
        // Arrange
        let error = Unavailable(reason: "Connection failed: Connection refused")

        // Act
        let actual_value = status(error)

        // Assert
        actual_value
        |> should
        |> be_equal(503)
        |> or_fail_with("Unavailable should give 503")
      }),
      it("returns 503 for TimedOut", fn() {
        // Arrange
        let error = TimedOut(timeout_ms: 2000)

        // Act
        let actual_value = status(error)

        // Assert
        actual_value
        |> should
        |> be_equal(503)
        |> or_fail_with("TimedOut should give 503")
      }),
      it("returns 502 for Rejected", fn() {
        // Arrange
        let error = Rejected(status: 400, body: "{\"error\":\"bad query\"}")

        // Act
        let actual_value = status(error)

        // Assert
        actual_value
        |> should
        |> be_equal(502)
        |> or_fail_with("Rejected should give 502")
      }),
      it("returns 502 for InvalidResponseBody", fn() {
        // Arrange
        let error = InvalidResponseBody(status: 200)

        // Act
        let actual_value = status(error)

        // Assert
        actual_value
        |> should
        |> be_equal(502)
        |> or_fail_with("InvalidResponseBody should give 502")
      }),
      it("returns 502 for NoRecording", fn() {
        // Arrange
        let error =
          NoRecording(
            method: "POST",
            url: "http://localhost:19200/notes/_search",
            details: "No recording matches",
          )

        // Act
        let actual_value = status(error)

        // Assert
        actual_value
        |> should
        |> be_equal(502)
        |> or_fail_with("NoRecording should give 502")
      }),
      it("returns 500 for InvalidUrl", fn() {
        // Arrange
        let error = InvalidUrl(reason: "the URL has no host")

        // Act
        let actual_value = status(error)

        // Assert
        actual_value
        |> should
        |> be_equal(500)
        |> or_fail_with("InvalidUrl should give 500")
      }),
    ]),
  ])
}
