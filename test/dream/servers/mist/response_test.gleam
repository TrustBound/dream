//// Tests for dream/servers/mist/response module.

import dream/http/cookie.{Cookie, Lax, None, create_cookie, create_secure_cookie}
import dream/http/header.{Header}
import dream/http/response.{File, Response, Stream, Text}
import dream/servers/mist/response as mist_response
import dream_test/matchers.{
  be_equal, contain, contain_string, or_fail_with, should,
}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import fixtures/mist_connection.{
  await_transfer, close_connection_socket, close_socket, closed_connection,
  open_connection, read_file_response, receive_file_chunks,
  start_accepting_factory, start_refusing_factory, stop_factory, watch_transfer,
}
import gleam/bit_array.{concat}
import gleam/bytes_tree.{from_string}
import gleam/erlang/process.{type Subject, new_subject, receive, send}
import gleam/http.{Get}
import gleam/http/response as http_response
import gleam/list.{repeat}
import gleam/option.{Some}
import gleam/yielder.{type Yielder, empty, repeatedly}
import matchers/count_mist_headers.{count_mist_headers}
import matchers/extract_all_mist_header_values.{extract_all_mist_header_values}
import matchers/extract_mist_header_value.{extract_mist_header_value}
import matchers/have_mist_header.{have_mist_header}
import matchers/have_mist_header_containing.{have_mist_header_containing}
import mist.{type Connection, type ResponseData, Bytes}
import simplifile.{delete, read_bits, write_bits}

// ============================================================================
// Tests
// ============================================================================

pub fn tests() -> TestSuite {
  describe("response", [
    convert_tests(),
    multiple_set_cookie_tests(),
    cookie_attribute_tests(),
    file_tests(),
    stream_tests(),
  ])
}

fn convert_tests() -> UnitNode {
  group("convert", [
    it("preserves status code", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 200,
          body: Text("Hello World"),
          headers: [Header("Content-Type", "text/plain; charset=utf-8")],
          cookies: [],
          content_type: Some("text/plain; charset=utf-8"),
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result.status
      |> should()
      |> be_equal(200)
      |> or_fail_with("Status should be 200")
    }),
    it("includes custom headers", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 200,
          body: Text("Hello World"),
          headers: [Header("X-Custom-Header", "custom-value")],
          cookies: [],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> have_mist_header("x-custom-header", "custom-value")
      |> or_fail_with("Should have custom header")
    }),
    it("includes content-type header", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 200,
          body: Text("Hello World"),
          headers: [Header("Content-Type", "text/plain; charset=utf-8")],
          cookies: [],
          content_type: Some("text/plain; charset=utf-8"),
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> have_mist_header("content-type", "text/plain; charset=utf-8")
      |> or_fail_with("Should have content-type header")
    }),
    it("converts simple cookie to Set-Cookie header", fn() {
      // Arrange
      let cookie = create_cookie("session", "abc123")
      let dream_response =
        Response(
          status: 200,
          body: Text("Hello"),
          headers: [],
          cookies: [cookie],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> have_mist_header_containing("set-cookie", "session=abc123")
      |> or_fail_with("Should have session cookie")
    }),
    it("preserves other headers when cookie present", fn() {
      // Arrange
      let cookie = create_cookie("session", "abc123")
      let dream_response =
        Response(
          status: 200,
          body: Text("Hello"),
          headers: [Header("X-Test", "value")],
          cookies: [cookie],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> have_mist_header("x-test", "value")
      |> or_fail_with("Should preserve X-Test header")
    }),
    it("preserves multiple headers", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 201,
          body: Text("Created"),
          headers: [
            Header("X-Request-ID", "req-123"),
            Header("Cache-Control", "no-cache"),
            Header("X-API-Version", "v2"),
          ],
          cookies: [],
          content_type: Some("application/json"),
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> have_mist_header("x-request-id", "req-123")
      |> or_fail_with("Should have X-Request-ID header")
    }),
    it("preserves cache-control header", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 201,
          body: Text("Created"),
          headers: [Header("Cache-Control", "no-cache")],
          cookies: [],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> have_mist_header("cache-control", "no-cache")
      |> or_fail_with("Should have Cache-Control header")
    }),
    it("includes Secure attribute for secure cookie", fn() {
      // Arrange
      let cookie = create_secure_cookie("auth_token", "secret123")
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [],
          cookies: [cookie],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> contain_string("Secure")
      |> or_fail_with("Should have Secure attribute")
    }),
    it("includes HttpOnly attribute for secure cookie", fn() {
      // Arrange
      let cookie = create_secure_cookie("auth_token", "secret123")
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [],
          cookies: [cookie],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> contain_string("HttpOnly")
      |> or_fail_with("Should have HttpOnly attribute")
    }),
    it("includes SameSite=Strict attribute for secure cookie", fn() {
      // Arrange
      let cookie = create_secure_cookie("auth_token", "secret123")
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [],
          cookies: [cookie],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> contain_string("SameSite=Strict")
      |> or_fail_with("Should have SameSite=Strict attribute")
    }),
  ])
}

fn multiple_set_cookie_tests() -> UnitNode {
  group("multiple Set-Cookie headers (RFC 6265)", [
    it("produces separate Set-Cookie headers for each cookie", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [],
          cookies: [
            create_cookie("session", "abc123"),
            create_cookie("theme", "dark"),
          ],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> count_mist_headers("set-cookie")
      |> be_equal(2)
      |> or_fail_with(
        "Each cookie must produce its own Set-Cookie header per RFC 6265",
      )
    }),
    it("each cookie value is individually present", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [],
          cookies: [
            create_cookie("session", "abc123"),
            create_cookie("theme", "dark"),
          ],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert — both cookie values appear as separate headers
      result
      |> should()
      |> have_mist_header_containing("set-cookie", "theme=dark")
      |> or_fail_with("Should have theme cookie header")
    }),
    it("session cookie value is present in its own header", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [],
          cookies: [
            create_cookie("session", "abc123"),
            create_cookie("theme", "dark"),
          ],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> have_mist_header_containing("set-cookie", "session=abc123")
      |> or_fail_with("Should have session cookie header")
    }),
    it("three cookies produce three separate Set-Cookie headers", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [],
          cookies: [
            create_cookie("a", "1"),
            create_cookie("b", "2"),
            create_cookie("c", "3"),
          ],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> count_mist_headers("set-cookie")
      |> be_equal(3)
      |> or_fail_with("Three cookies must produce three Set-Cookie headers")
    }),
    it(
      "manual Set-Cookie in headers coexists with cookies from cookies field",
      fn() {
        // Arrange — one cookie via headers, one via cookies field
        let dream_response =
          Response(
            status: 200,
            body: Text("OK"),
            headers: [Header("Set-Cookie", "manual=fromheader; Path=/")],
            cookies: [create_cookie("session", "abc123")],
            content_type: option.None,
          )

        // Act
        let result = convert(dream_response)

        // Assert — both must survive as separate headers
        result
        |> should()
        |> have_mist_header_containing("set-cookie", "session=abc123")
        |> or_fail_with("Cookie field cookie should be preserved")
      },
    ),
    it(
      "manual Set-Cookie in headers and cookies field produce two Set-Cookie headers",
      fn() {
        // Arrange — one cookie via headers, one via cookies field
        let dream_response =
          Response(
            status: 200,
            body: Text("OK"),
            headers: [Header("Set-Cookie", "manual=fromheader; Path=/")],
            cookies: [create_cookie("session", "abc123")],
            content_type: option.None,
          )

        // Act
        let result = convert(dream_response)

        // Assert
        result
        |> should()
        |> count_mist_headers("set-cookie")
        |> be_equal(2)
        |> or_fail_with(
          "Manual Set-Cookie header and cookie field should both be present",
        )
      },
    ),
    it(
      "manual Set-Cookie in headers is preserved alongside cookies field",
      fn() {
        // Arrange — one cookie via headers, one via cookies field
        let dream_response =
          Response(
            status: 200,
            body: Text("OK"),
            headers: [Header("Set-Cookie", "manual=fromheader; Path=/")],
            cookies: [create_cookie("session", "abc123")],
            content_type: option.None,
          )

        // Act
        let result = convert(dream_response)

        // Assert
        result
        |> should()
        |> have_mist_header_containing("set-cookie", "manual=fromheader")
        |> or_fail_with("Manual Set-Cookie header should be preserved")
      },
    ),
    it("duplicate non-set-cookie headers are still deduplicated", fn() {
      // Arrange — two headers with the same non-cookie name
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [
            Header("X-Request-ID", "first"),
            Header("X-Request-ID", "second"),
          ],
          cookies: [],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert — set_header replaces, so only the last value should remain
      result
      |> should()
      |> count_mist_headers("x-request-id")
      |> be_equal(1)
      |> or_fail_with(
        "Non-cookie duplicate headers should be deduplicated by set_header",
      )
    }),
    it("cookies with attributes each get their own header", fn() {
      // Arrange — mix of simple and secure cookies
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [],
          cookies: [
            create_cookie("preferences", "lang=en"),
            create_secure_cookie("auth_token", "secret123"),
          ],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert — both cookies present, secure one has its attributes
      result
      |> should()
      |> extract_all_mist_header_values("set-cookie")
      |> contain("auth_token=secret123; Secure; HttpOnly; SameSite=Strict")
      |> or_fail_with(
        "Secure cookie should have all attributes in its own header",
      )
    }),
    it("cookies with attributes produce two Set-Cookie headers", fn() {
      // Arrange — mix of simple and secure cookies
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [],
          cookies: [
            create_cookie("preferences", "lang=en"),
            create_secure_cookie("auth_token", "secret123"),
          ],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> count_mist_headers("set-cookie")
      |> be_equal(2)
      |> or_fail_with("Both cookies should produce separate Set-Cookie headers")
    }),
    it("simple cookie is present alongside a secure cookie", fn() {
      // Arrange — mix of simple and secure cookies
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [],
          cookies: [
            create_cookie("preferences", "lang=en"),
            create_secure_cookie("auth_token", "secret123"),
          ],
          content_type: option.None,
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> have_mist_header_containing("set-cookie", "preferences=lang=en")
      |> or_fail_with("Simple cookie should be present")
    }),
    it("cookies alongside other headers don't interfere", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [
            Header("X-Custom", "value1"),
            Header("Cache-Control", "no-store"),
          ],
          cookies: [
            create_cookie("session", "abc"),
            create_cookie("csrf", "token123"),
          ],
          content_type: Some("text/html"),
        )

      // Act
      let result = convert(dream_response)

      // Assert — all headers coexist correctly
      result
      |> should()
      |> have_mist_header("content-type", "text/html")
      |> or_fail_with("Content-type should be preserved")
    }),
    it("cookies alongside other headers produce two Set-Cookie headers", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [
            Header("X-Custom", "value1"),
            Header("Cache-Control", "no-store"),
          ],
          cookies: [
            create_cookie("session", "abc"),
            create_cookie("csrf", "token123"),
          ],
          content_type: Some("text/html"),
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> count_mist_headers("set-cookie")
      |> be_equal(2)
      |> or_fail_with("Both cookies should be present")
    }),
    it("custom header is preserved alongside cookies", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [
            Header("X-Custom", "value1"),
            Header("Cache-Control", "no-store"),
          ],
          cookies: [
            create_cookie("session", "abc"),
            create_cookie("csrf", "token123"),
          ],
          content_type: Some("text/html"),
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> have_mist_header("x-custom", "value1")
      |> or_fail_with("Custom header should be preserved")
    }),
    it("cache-control header is preserved alongside cookies", fn() {
      // Arrange
      let dream_response =
        Response(
          status: 200,
          body: Text("OK"),
          headers: [
            Header("X-Custom", "value1"),
            Header("Cache-Control", "no-store"),
          ],
          cookies: [
            create_cookie("session", "abc"),
            create_cookie("csrf", "token123"),
          ],
          content_type: Some("text/html"),
        )

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> have_mist_header("cache-control", "no-store")
      |> or_fail_with("Cache-Control should be preserved")
    }),
  ])
}

fn cookie_attribute_tests() -> UnitNode {
  group("cookie attributes", [
    it("writes Max-Age, Domain, Path and SameSite=Lax", fn() {
      // Arrange
      let cookie =
        Cookie(
          name: "id",
          value: "1",
          expires: option.None,
          max_age: Some(3600),
          domain: Some("example.com"),
          path: Some("/app"),
          secure: False,
          http_only: False,
          same_site: Some(Lax),
        )
      let dream_response = response_with_cookie(cookie)

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> be_equal(
        "id=1; Max-Age=3600; Domain=example.com; Path=/app; SameSite=Lax",
      )
      |> or_fail_with("Each attribute should be in the Set-Cookie header")
    }),
    it("writes SameSite=None", fn() {
      // Arrange
      let cookie =
        Cookie(
          name: "id",
          value: "1",
          expires: option.None,
          max_age: option.None,
          domain: option.None,
          path: option.None,
          secure: True,
          http_only: False,
          same_site: Some(None),
        )
      let dream_response = response_with_cookie(cookie)

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> be_equal("id=1; Secure; SameSite=None")
      |> or_fail_with("SameSite=None should follow Secure")
    }),
    it("writes Expires as an HTTP date", fn() {
      // Arrange
      let dream_response = response_with_cookie(expiring_cookie(1_700_000_000))

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> be_equal("id=1; Expires=Tue, 14 Nov 2023 22:13:20 GMT")
      |> or_fail_with(
        "Expires should be the IMF-fixdate Tue, 14 Nov 2023 22:13:20 GMT",
      )
    }),
    it("writes Expires for the start of the Unix epoch", fn() {
      // Arrange
      let dream_response = response_with_cookie(expiring_cookie(0))

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> be_equal("id=1; Expires=Thu, 01 Jan 1970 00:00:00 GMT")
      |> or_fail_with(
        "Expires should be the IMF-fixdate Thu, 01 Jan 1970 00:00:00 GMT",
      )
    }),
    it("writes Expires for a time before the Unix epoch", fn() {
      // Arrange
      let dream_response = response_with_cookie(expiring_cookie(-1))

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> be_equal("id=1; Expires=Wed, 31 Dec 1969 23:59:59 GMT")
      |> or_fail_with(
        "Expires should be the IMF-fixdate Wed, 31 Dec 1969 23:59:59 GMT",
      )
    }),
    it("writes Expires for a date before 2000", fn() {
      // Arrange
      let dream_response = response_with_cookie(expiring_cookie(915_148_799))

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> be_equal("id=1; Expires=Thu, 31 Dec 1998 23:59:59 GMT")
      |> or_fail_with(
        "Expires should be the IMF-fixdate Thu, 31 Dec 1998 23:59:59 GMT",
      )
    }),
    it("writes Expires for the leap day of 2000", fn() {
      // Arrange
      let dream_response = response_with_cookie(expiring_cookie(951_782_400))

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> be_equal("id=1; Expires=Tue, 29 Feb 2000 00:00:00 GMT")
      |> or_fail_with(
        "Expires should be the IMF-fixdate Tue, 29 Feb 2000 00:00:00 GMT",
      )
    }),
    it("writes Expires for the leap day of 2024", fn() {
      // Arrange
      let dream_response = response_with_cookie(expiring_cookie(1_709_208_000))

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> be_equal("id=1; Expires=Thu, 29 Feb 2024 12:00:00 GMT")
      |> or_fail_with(
        "Expires should be the IMF-fixdate Thu, 29 Feb 2024 12:00:00 GMT",
      )
    }),
    it("writes Expires for a date in July", fn() {
      // Arrange
      let dream_response = response_with_cookie(expiring_cookie(1_751_328_000))

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> be_equal("id=1; Expires=Tue, 01 Jul 2025 00:00:00 GMT")
      |> or_fail_with(
        "Expires should be the IMF-fixdate Tue, 01 Jul 2025 00:00:00 GMT",
      )
    }),
    it("writes Expires for the last second of year 9999", fn() {
      // Arrange
      let dream_response =
        response_with_cookie(expiring_cookie(253_402_300_799))

      // Act
      let result = convert(dream_response)

      // Assert
      result
      |> should()
      |> extract_mist_header_value("set-cookie")
      |> be_equal("id=1; Expires=Fri, 31 Dec 9999 23:59:59 GMT")
      |> or_fail_with(
        "Expires should be the IMF-fixdate Fri, 31 Dec 9999 23:59:59 GMT",
      )
    }),
  ])
}

fn file_tests() -> UnitNode {
  group("file bodies", [
    it("delivers the original binary bytes with native framing", fn() {
      // Arrange
      let path = "examples/static/public/images/logo.png"
      let assert Ok(expected) = read_bits(path)

      // Act
      let result = convert(create_file_response(path))
      let bytes = read_file_response(result.body)

      // Assert
      #(bytes, result.headers)
      |> should()
      |> be_equal(#(Ok(expected), []))
      |> or_fail_with("The transport owns the framing")
    }),
    it("returns 404 when the file has disappeared", fn() {
      // Arrange
      let response = create_file_response("build/missing-asset.jpg")

      // Act
      let result = convert(response)

      // Assert
      result.status
      |> should()
      |> be_equal(404)
      |> or_fail_with("Missing asset")
    }),
    it("returns 404 when a directory cannot be opened as a file", fn() {
      // Arrange
      let response = create_file_response("examples/static/public")

      // Act
      let result = convert(response)

      // Assert
      result.status |> should() |> be_equal(404) |> or_fail_with("Directory")
    }),
    it("sends an empty file without a stream", fn() {
      // Arrange
      let path = "build/empty-response.bin"
      let assert Ok(Nil) = write_bits(path, <<>>)

      // Act
      let result = convert(create_file_response(path))
      let assert Ok(Nil) = delete(path)

      // Assert
      result.body
      |> should()
      |> be_equal(Bytes(from_string("")))
      |> or_fail_with("Empty file")
    }),
    it("sends a large file in bounded chunks including its uneven tail", fn() {
      // Arrange
      let factory = start_accepting_factory()
      let #(connection, client) = open_connection(<<>>, factory)
      watch_transfer(factory, False, connection)
      let request = mist_connection.request(Get, "/", [], connection)
      let path = "build/large-response.bin"
      let contents = create_large_file(path)

      // Act
      let _response = mist_response.convert(request, create_file_response(path))
      let bytes = receive_file_chunks(client)
      let outcome = await_transfer(factory)
      close_socket(client)
      stop_factory(factory)
      let assert Ok(Nil) = delete(path)

      // Assert
      #(outcome, bytes)
      |> should()
      |> be_equal(#("completed", contents))
      |> or_fail_with("Exact bytes and final chunk")
    }),
    it("aborts the transfer if the socket closes after the headers", fn() {
      // Arrange
      let factory = start_accepting_factory()
      let #(connection, client) = open_connection(<<>>, factory)
      watch_transfer(factory, True, connection)
      let request = mist_connection.request(Get, "/", [], connection)
      let path = "build/interrupted-response.bin"
      let _contents = create_large_file(path)

      // Act
      let _response = mist_response.convert(request, create_file_response(path))
      let outcome = await_transfer(factory)
      close_socket(client)
      stop_factory(factory)
      let assert Ok(Nil) = delete(path)

      // Assert
      outcome
      |> should()
      |> contain_string("File transfer failed")
      |> or_fail_with("A partial transfer must not finish normally")
    }),
  ])
}

fn create_large_file(path) {
  let contents = concat(repeat(<<255, 0, 10>>, 90_001))
  let assert Ok(Nil) = write_bits(path, contents)
  contents
}

fn create_file_response(path) {
  Response(
    200,
    File(path),
    [Header("Content-Length", "123"), Header("Transfer-Encoding", "chunked")],
    [],
    option.None,
  )
}

fn stream_tests() -> UnitNode {
  group("stream bodies", [
    it(
      "convert answers 400 when the chunk process of a stream cannot start",
      fn() {
        // Arrange
        let factory = start_refusing_factory()
        let #(connection, client) = open_connection(<<>>, factory)
        let request = mist_connection.request(Get, "/", [], connection)
        let dream_response = stream_response(empty())

        // Act
        let result = mist_response.convert(request, dream_response)
        close_socket(client)
        stop_factory(factory)

        // Assert
        result.status
        |> should()
        |> be_equal(400)
        |> or_fail_with("mist answers 400 when it cannot start the process")
      },
    ),
    it("convert stops reading a stream when a chunk cannot be sent", fn() {
      // Arrange
      let factory = start_accepting_factory()
      let #(connection, client) = open_connection(<<>>, factory)
      let request = mist_connection.request(Get, "/", [], connection)
      let reads = new_subject()
      let stream =
        repeatedly(fn() { read_after_client_left(reads, connection) })

      // Act
      let _response = mist_response.convert(request, stream_response(stream))
      let read_count = count_reads(reads, 0)
      close_socket(client)
      stop_factory(factory)

      // Assert
      read_count
      |> should()
      |> be_equal(1)
      |> or_fail_with("The stream should be read once, then stop")
    }),
  ])
}

/// A cookie that sets only `Expires`, to `seconds_since_epoch`.
fn expiring_cookie(seconds_since_epoch: Int) -> cookie.Cookie {
  Cookie(
    name: "id",
    value: "1",
    expires: Some(seconds_since_epoch),
    max_age: option.None,
    domain: option.None,
    path: option.None,
    secure: False,
    http_only: False,
    same_site: option.None,
  )
}

fn response_with_cookie(cookie: cookie.Cookie) -> response.Response {
  Response(
    status: 200,
    body: Text(""),
    headers: [],
    cookies: [cookie],
    content_type: option.None,
  )
}

fn stream_response(stream: Yielder(BitArray)) -> response.Response {
  Response(
    status: 200,
    body: Stream(stream),
    headers: [],
    cookies: [],
    content_type: option.None,
  )
}

/// Closes the socket, as if the client went away, records one read and
/// gives a chunk.
fn read_after_client_left(
  reads: Subject(Nil),
  connection: Connection,
) -> BitArray {
  close_connection_socket(connection)
  send(reads, Nil)
  <<"chunk":utf8>>
}

/// Counts reads until none comes for 300 ms. Stops at 5, because a stream
/// that never stops would read forever.
fn count_reads(reads: Subject(Nil), count: Int) -> Int {
  case count >= 5, receive(reads, 300) {
    True, _ -> count
    False, Ok(Nil) -> count_reads(reads, count + 1)
    False, Error(Nil) -> count
  }
}

/// Converts a response that has no stream body. Such a body does not use the
/// connection of the request, so a closed connection is enough.
fn convert(
  dream_response: response.Response,
) -> http_response.Response(ResponseData) {
  mist_response.convert(
    mist_connection.request(Get, "/", [], closed_connection(<<>>)),
    dream_response,
  )
}
