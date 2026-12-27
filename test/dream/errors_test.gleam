//// Error categories and their original, inspectable causes.

import dream/http/error.{
  BadRequest, Conflict, Forbidden, InternalServerError, NotFound, Unauthorized,
  UnprocessableContent,
}
import dream/http/header.{Header}
import dream/http/request.{InvalidUtf8, MalformedBody, ReadFailed}
import dream/http/response.{Response, create_text_response}
import dream/servers/mist/sse.{EventWriteFailed}
import dream/servers/mist/websocket.{SendFailed}
import dream/services/broadcaster.{CountTimeout}
import dream_errors.{Failed, Invalid, Retry, Unavailable}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/option.{None, Some}
import glisten/socket.{Closed, Econnreset, Timeout}
import snippets/doc_error_body_text.{classify_body_text_failure}
import snippets/doc_error_count.{classify_count_failure}
import snippets/doc_error_event.{classify_event_failure}
import snippets/doc_error_http.{classify_http_failure}
import snippets/doc_error_send.{classify_send_failure}
import snippets/shared_failure.{handle_failure}

pub fn tests() -> TestSuite {
  describe("Dream Errors", [
    it("suggests another attempt after the specified delay", fn() {
      // Arrange
      let failure = Retry("private", "cause", Some(45))
      let expected = create_text_response(503, "Service unavailable")

      // Act
      let answer = handle_failure(failure)

      // Assert
      answer
      |> should
      |> be_equal(
        Response(..expected, headers: [
          Header("Retry-After", "45"),
          ..expected.headers
        ]),
      )
      |> or_fail_with(
        "The public response should only contain the safe status, message and headers",
      )
    }),
    it("keeps an immediate retry delay", fn() {
      // Arrange
      let failure = Retry("private", "cause", Some(0))
      let expected = create_text_response(503, "Service unavailable")

      // Act
      let answer = handle_failure(failure)

      // Assert
      answer
      |> should
      |> be_equal(
        Response(..expected, headers: [
          Header("Retry-After", "0"),
          ..expected.headers
        ]),
      )
      |> or_fail_with(
        "The public response should only contain the safe status, message and headers",
      )
    }),
    it("omits the retry header when the delay is unknown", fn() {
      // Arrange
      let failure = Retry("private", "cause", None)
      let expected = create_text_response(503, "Service unavailable")

      // Act
      let answer = handle_failure(failure)

      // Assert
      answer
      |> should
      |> be_equal(expected)
      |> or_fail_with(
        "The public response should only contain the safe status, message and headers",
      )
    }),
    it("omits a negative retry delay", fn() {
      // Arrange
      let failure = Retry("private", "cause", Some(-1))
      let expected = create_text_response(503, "Service unavailable")

      // Act
      let answer = handle_failure(failure)

      // Assert
      answer
      |> should
      |> be_equal(expected)
      |> or_fail_with(
        "The public response should only contain the safe status, message and headers",
      )
    }),
    it("keeps missing identifiers private", fn() {
      // Arrange
      let failure = dream_errors.NotFound("private", "cause")
      let expected = create_text_response(404, "Not found")

      // Act
      let answer = handle_failure(failure)

      // Assert
      answer
      |> should
      |> be_equal(expected)
      |> or_fail_with(
        "The public response should only contain the safe status, message and headers",
      )
    }),
    it("keeps conflicting keys private", fn() {
      // Arrange
      let failure = dream_errors.Conflict("private", "cause")
      let expected = create_text_response(409, "Conflict")

      // Act
      let answer = handle_failure(failure)

      // Assert
      answer
      |> should
      |> be_equal(expected)
      |> or_fail_with(
        "The public response should only contain the safe status, message and headers",
      )
    }),
    it("rejects invalid input without echoing it", fn() {
      // Arrange
      let failure = dream_errors.Invalid("private", "cause")
      let expected = create_text_response(422, "Invalid input")

      // Act
      let answer = handle_failure(failure)

      // Assert
      answer
      |> should
      |> be_equal(expected)
      |> or_fail_with(
        "The public response should only contain the safe status, message and headers",
      )
    }),
    it("reports an outage without promising a safe retry", fn() {
      // Arrange
      let failure = dream_errors.Unavailable("private", "cause")
      let expected = create_text_response(503, "Service unavailable")

      // Act
      let answer = handle_failure(failure)

      // Assert
      answer
      |> should
      |> be_equal(expected)
      |> or_fail_with(
        "The public response should only contain the safe status, message and headers",
      )
    }),
    it("reports a gateway timeout without leaking the host", fn() {
      // Arrange
      let failure = dream_errors.Timeout("private", "cause")
      let expected = create_text_response(504, "Gateway timeout")

      // Act
      let answer = handle_failure(failure)

      // Assert
      answer
      |> should
      |> be_equal(expected)
      |> or_fail_with(
        "The public response should only contain the safe status, message and headers",
      )
    }),
    it("keeps internal details private", fn() {
      // Arrange
      let failure = dream_errors.Failed("private", "cause")
      let expected = create_text_response(500, "Internal server error")

      // Act
      let answer = handle_failure(failure)

      // Assert
      answer
      |> should
      |> be_equal(expected)
      |> or_fail_with(
        "The public response should only contain the safe status, message and headers",
      )
    }),
    it("retains NotFound as NotFound", fn() {
      // Arrange
      let failure = NotFound("missing resource")

      // Act
      let actual = classify_http_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(dream_errors.NotFound("missing resource", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains Conflict as Conflict", fn() {
      // Arrange
      let failure = Conflict("missing resource")

      // Act
      let actual = classify_http_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(dream_errors.Conflict("missing resource", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains Unauthorized as Invalid", fn() {
      // Arrange
      let failure = Unauthorized("missing resource")

      // Act
      let actual = classify_http_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(Invalid("missing resource", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains Forbidden as Invalid", fn() {
      // Arrange
      let failure = Forbidden("missing resource")

      // Act
      let actual = classify_http_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(Invalid("missing resource", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains BadRequest as Invalid", fn() {
      // Arrange
      let failure = BadRequest("missing resource")

      // Act
      let actual = classify_http_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(Invalid("missing resource", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains UnprocessableContent as Invalid", fn() {
      // Arrange
      let failure = UnprocessableContent("missing resource")

      // Act
      let actual = classify_http_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(Invalid("missing resource", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains InternalServerError as Failed", fn() {
      // Arrange
      let failure = InternalServerError("missing resource")

      // Act
      let actual = classify_http_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(Failed("missing resource", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains InvalidUtf8 as Invalid", fn() {
      // Arrange
      let failure = InvalidUtf8

      // Act
      let actual = classify_body_text_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(Invalid("Request body is not valid UTF-8", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains ReadFailed(MalformedBody) as Failed", fn() {
      // Arrange
      let failure = ReadFailed(MalformedBody)

      // Act
      let actual = classify_body_text_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(Failed("Request body could not be read", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains SendFailed(Closed) as Unavailable", fn() {
      // Arrange
      let failure = SendFailed(Closed)

      // Act
      let actual = classify_send_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(Unavailable("WebSocket closed", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains SendFailed(Timeout) as Timeout", fn() {
      // Arrange
      let failure = SendFailed(Timeout)

      // Act
      let actual = classify_send_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(dream_errors.Timeout("WebSocket write timed out", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains SendFailed(Econnreset) as Failed", fn() {
      // Arrange
      let failure = SendFailed(Econnreset)

      // Act
      let actual = classify_send_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(Failed("WebSocket write failed", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains EventWriteFailed as Unavailable", fn() {
      // Arrange
      let failure = EventWriteFailed

      // Act
      let actual = classify_event_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(Unavailable("Event stream write failed", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
    it("retains CountTimeout as Timeout", fn() {
      // Arrange
      let failure = CountTimeout

      // Act
      let actual = classify_count_failure(failure)

      // Assert
      actual
      |> should()
      |> be_equal(dream_errors.Timeout("Subscriber count timed out", failure))
      |> or_fail_with(
        "The category, message and original cause must all survive",
      )
    }),
  ])
}
