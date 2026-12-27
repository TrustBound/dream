//// Tests for dream/http/response module.

import dream/http/response.{
  create_empty_response, create_html_response, create_json_response,
  create_redirect_response, create_text_response,
}
import dream/http/status.{found, no_content, ok}
import dream_test/matchers.{be_equal, be_some, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import matchers/extract_body_text.{extract_body_text}
import matchers/extract_first_header_value.{extract_first_header_value}

// ============================================================================
// Tests
// ============================================================================

pub fn tests() -> TestSuite {
  describe("response", [
    group("create_json_response", [
      it("sets status correctly", fn() {
        // Arrange
        let body = "{\"message\": \"Hello\"}"

        // Act
        let response = create_json_response(ok, body)

        // Assert
        response.status
        |> should()
        |> be_equal(200)
        |> or_fail_with("Status should be 200")
      }),
      it("sets content type to application/json", fn() {
        // Arrange
        let body = "{\"message\": \"Hello\"}"

        // Act
        let response = create_json_response(ok, body)

        // Assert
        response.content_type
        |> should()
        |> be_some()
        |> be_equal("application/json; charset=utf-8")
        |> or_fail_with("Content type should be JSON")
      }),
      it("sets body text", fn() {
        // Arrange
        let body = "{\"message\": \"Hello\"}"

        // Act
        let response = create_json_response(ok, body)

        // Assert
        response
        |> should()
        |> extract_body_text()
        |> be_equal(body)
        |> or_fail_with("Body should match input")
      }),
    ]),
    group("create_html_response", [
      it("sets status correctly", fn() {
        // Arrange
        let html = "<h1>Hello</h1>"

        // Act
        let response = create_html_response(ok, html)

        // Assert
        response.status
        |> should()
        |> be_equal(200)
        |> or_fail_with("Status should be 200")
      }),
      it("sets content type to text/html", fn() {
        // Arrange
        let html = "<h1>Hello</h1>"

        // Act
        let response = create_html_response(ok, html)

        // Assert
        response.content_type
        |> should()
        |> be_some()
        |> be_equal("text/html; charset=utf-8")
        |> or_fail_with("Content type should be HTML")
      }),
    ]),
    group("create_text_response", [
      it("sets status correctly", fn() {
        // Arrange
        let text = "Hello"

        // Act
        let response = create_text_response(ok, text)

        // Assert
        response.status
        |> should()
        |> be_equal(200)
        |> or_fail_with("Status should be 200")
      }),
      it("sets content type to text/plain", fn() {
        // Arrange
        let text = "Hello"

        // Act
        let response = create_text_response(ok, text)

        // Assert
        response.content_type
        |> should()
        |> be_some()
        |> be_equal("text/plain; charset=utf-8")
        |> or_fail_with("Content type should be plain text")
      }),
    ]),
    group("create_redirect_response", [
      it("sets status to redirect code", fn() {
        // Arrange
        let location = "/users/123"

        // Act
        let response = create_redirect_response(found, location)

        // Assert
        response.status
        |> should()
        |> be_equal(302)
        |> or_fail_with("Status should be 302")
      }),
      it("sets Location header", fn() {
        // Arrange
        let location = "/users/123"

        // Act
        let response = create_redirect_response(found, location)

        // Assert
        response.headers
        |> should()
        |> extract_first_header_value()
        |> be_equal(location)
        |> or_fail_with("Location header should be set")
      }),
    ]),
    group("create_empty_response", [
      it("sets status correctly", fn() {
        // Act
        let response = create_empty_response(no_content)

        // Assert
        response.status
        |> should()
        |> be_equal(204)
        |> or_fail_with("Status should be 204")
      }),
      it("has empty body", fn() {
        // Act
        let response = create_empty_response(no_content)

        // Assert
        response
        |> should()
        |> extract_body_text()
        |> be_equal("")
        |> or_fail_with("Body should be empty")
      }),
    ]),
  ])
}
