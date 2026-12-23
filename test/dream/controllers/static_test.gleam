//// Tests for dream/controllers/static module.
////
//// Each test builds its own folder under build/static_controller_test, so
//// tests that run at the same time do not share files.

import dream/controllers/static.{
  type Config, default_config, remove_index, serve, set_custom_404,
  set_directory_listing,
}
import dream/http/header.{Header}
import dream/http/request.{Get}
import dream/http/response.{type Response, File, Response, Text}
import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import fixtures/request.{create_request} as _
import gleam/option.{Some}
import matchers/extract_body_text.{extract_body_text}
import matchers/extract_response_status.{extract_response_status}
import simplifile.{
  type FileError, Enoent, create_directory_all, delete, describe_error,
  is_directory, read_bits, read_directory, set_permissions_octal, write,
  write_bits,
}

const fixture_root = "build/static_controller_test"

// ============================================================================
// Tests
// ============================================================================

pub fn tests() -> TestSuite {
  describe("static", [
    file_tests(),
    directory_tests(),
    directory_listing_tests(),
  ])
}

fn file_tests() -> UnitNode {
  group("files", [
    it("treats a path below a regular file as missing", fn() {
      // Arrange
      let root = fresh_directory("file_as_directory")
      let assert Ok(Nil) = write(root <> "/parent", "private contents")

      // Act
      let response = serve_path(root, "parent/child.txt", default_config())

      // Assert
      response
      |> should()
      |> be_equal(default_not_found())
      |> or_fail_with(
        "A non-directory parent must not reveal the file or its path",
      )
    }),
    it("serves a text file with its MIME type and length", fn() {
      // Arrange
      let root = fresh_directory("text_file")
      let assert Ok(Nil) = write(root <> "/app.css", "body {}")

      // Act
      let response = serve_path(root, "app.css", default_config())

      // Assert
      response
      |> should()
      |> be_equal(Response(
        status: 200,
        body: File(root <> "/app.css"),
        headers: [
          Header("Content-Type", "text/css"),
          Header("Content-Length", "7"),
        ],
        cookies: [],
        content_type: Some("text/css"),
      ))
      |> or_fail_with("Should serve app.css as text/css with length 7")
    }),
    it("serves a file without an extension as application/octet-stream", fn() {
      // Arrange
      let root = fresh_directory("no_extension")
      let assert Ok(Nil) = write(root <> "/LICENSE", "MIT")

      // Act
      let response = serve_path(root, "LICENSE", default_config())

      // Assert
      response.content_type
      |> should()
      |> be_equal(Some("application/octet-stream"))
      |> or_fail_with("A file with no extension should be octet-stream")
    }),
    it("returns the default 404 for a file that cannot be read", fn() {
      // Arrange
      let root = fresh_directory("unreadable_file")
      let path = root <> "/secret.txt"
      let assert Ok(Nil) = write(path, "hidden")
      let assert Ok(Nil) = set_permissions_octal(path, 0o000)

      // Act
      let response = serve_path(root, "secret.txt", default_config())
      let assert Ok(Nil) = set_permissions_octal(path, 0o644)

      // Assert
      response
      |> should()
      |> be_equal(default_not_found())
      |> or_fail_with("A file that cannot be read should get the default 404")
    }),
    it("defers sending a binary file and reports its exact size", fn() {
      // Arrange
      let root = fresh_directory("binary_file")
      let assert Ok(png_bytes) =
        read_bits("examples/static/public/images/logo.png")
      let assert Ok(Nil) = write_bits(root <> "/pixel.png", png_bytes)

      // Act
      let response = serve_path(root, "pixel.png", default_config())

      // Assert
      response
      |> should()
      |> be_equal(Response(
        status: 200,
        body: File(root <> "/pixel.png"),
        headers: [
          Header("Content-Type", "image/png"),
          Header("Content-Length", "133"),
        ],
        cookies: [],
        content_type: Some("image/png"),
      ))
      |> or_fail_with(
        "A real PNG should keep its byte length and image/png media type",
      )
    }),
    it("counts the bytes of a UTF-8 text file in its length", fn() {
      // Arrange
      let root = fresh_directory("utf8_file")
      let assert Ok(Nil) = write(root <> "/note.txt", "héllo ✓")

      // Act
      let response = serve_path(root, "note.txt", default_config())

      // Assert
      response
      |> should()
      |> be_equal(Response(
        status: 200,
        body: File(root <> "/note.txt"),
        headers: [
          Header("Content-Type", "text/plain"),
          Header("Content-Length", "10"),
        ],
        cookies: [],
        content_type: Some("text/plain"),
      ))
      |> or_fail_with("The UTF-8 text is 10 bytes")
    }),
    it("serves an empty file with length 0", fn() {
      // Arrange
      let root = fresh_directory("empty_file")
      let assert Ok(Nil) = write(root <> "/empty.txt", "")

      // Act
      let response = serve_path(root, "empty.txt", default_config())

      // Assert
      response
      |> should()
      |> be_equal(Response(
        status: 200,
        body: File(root <> "/empty.txt"),
        headers: [
          Header("Content-Type", "text/plain"),
          Header("Content-Length", "0"),
        ],
        cookies: [],
        content_type: Some("text/plain"),
      ))
      |> or_fail_with("An empty file should be 200 with length 0")
    }),
  ])
}

fn directory_tests() -> UnitNode {
  group("directories", [
    it("serves index.html for the root when the file path is empty", fn() {
      // Arrange
      let root = fresh_directory("root_index")
      let assert Ok(Nil) = write(root <> "/index.html", "<h1>Home</h1>")

      // Act
      let response = serve_path(root, "", default_config())

      // Assert
      response.body
      |> should()
      |> be_equal(File(root <> "/index.html"))
      |> or_fail_with("An empty file path should serve the root index.html")
    }),
    it("serves index.html of a sub-directory", fn() {
      // Arrange
      let root = fresh_directory("sub_index")
      let assert Ok(Nil) = create_directory_all(root <> "/docs")
      let assert Ok(Nil) = write(root <> "/docs/index.html", "<h1>Docs</h1>")

      // Act
      let response = serve_path(root, "docs", default_config())

      // Assert
      response.body
      |> should()
      |> be_equal(File(root <> "/docs/index.html"))
      |> or_fail_with("A directory should serve its index.html")
    }),
    it("returns 404 for a directory without index.html", fn() {
      // Arrange
      let root = fresh_directory("no_index")
      let assert Ok(Nil) = create_directory_all(root <> "/empty")

      // Act
      let response = serve_path(root, "empty", default_config())

      // Assert
      response
      |> should()
      |> be_equal(default_not_found())
      |> or_fail_with("A directory without index.html should get a 404")
    }),
    it("does not serve index.html when the index is turned off", fn() {
      // Arrange
      let root = fresh_directory("index_off")
      let assert Ok(Nil) = write(root <> "/index.html", "<h1>Home</h1>")
      let config = remove_index(default_config())

      // Act
      let response = serve_path(root, "", config)

      // Assert
      response
      |> should()
      |> extract_response_status()
      |> be_equal(404)
      |> or_fail_with("remove_index should not serve index.html")
    }),
    it("uses the custom 404 handler for a directory without an index", fn() {
      // Arrange
      let root = fresh_directory("custom_not_found")
      let config =
        default_config()
        |> remove_index()
        |> set_custom_404(custom_not_found)

      // Act
      let response = serve_path(root, "", config)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> be_equal("custom not found")
      |> or_fail_with("The custom 404 handler should answer")
    }),
  ])
}

fn directory_listing_tests() -> UnitNode {
  group("directory listing", [
    it("lists the sorted entries of a directory as HTML", fn() {
      // Arrange
      let root = fresh_directory("listing")
      let assert Ok(Nil) = write(root <> "/b.txt", "b")
      let assert Ok(Nil) = write(root <> "/a.txt", "a")
      let config =
        default_config()
        |> set_directory_listing()

      // Act
      let response = serve_path(root, "", config)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> contain_string(
        "    <li><a href=\"a.txt\">a.txt</a></li>\n    <li><a href=\"b.txt\">b.txt</a></li>",
      )
      |> or_fail_with("The listing should link each entry in sorted order")
    }),
    it("titles the listing with the request path", fn() {
      // Arrange
      let root = fresh_directory("listing_title")
      let config =
        default_config()
        |> set_directory_listing()

      // Act
      let response = serve_path(root, "", config)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> contain_string("<title>Index of /assets/</title>")
      |> or_fail_with("The listing title should name the request path")
    }),
    it("answers a listing with status 200 and an HTML content type", fn() {
      // Arrange
      let root = fresh_directory("listing_headers")
      let config =
        default_config()
        |> set_directory_listing()

      // Act
      let response = serve_path(root, "", config)

      // Assert
      #(response.status, response.headers, response.content_type)
      |> should()
      |> be_equal(#(
        200,
        [Header("Content-Type", "text/html; charset=utf-8")],
        Some("text/html; charset=utf-8"),
      ))
      |> or_fail_with("A listing should be 200 text/html")
    }),
    it("returns the default 404 when the directory cannot be read", fn() {
      // Arrange
      let root = fresh_directory("unreadable_directory")
      let directory = root <> "/locked"
      let assert Ok(Nil) = create_directory_all(directory)
      let assert Ok(Nil) = set_permissions_octal(directory, 0o000)
      let config =
        default_config()
        |> set_directory_listing()

      // Act
      let response = serve_path(root, "locked", config)
      let assert Ok(Nil) = set_permissions_octal(directory, 0o755)

      // Assert
      response
      |> should()
      |> be_equal(default_not_found())
      |> or_fail_with("A directory that cannot be read should get the 404")
    }),
    it("escapes a file name with markup in the link text and href", fn() {
      // Arrange
      let root = fresh_directory("listing_markup")
      let name = "<img src=x onerror=\"alert(1)\">.txt"
      let assert Ok(Nil) = write(root <> "/" <> name, "x")
      let config =
        default_config()
        |> set_directory_listing()

      // Act
      let response = serve_path(root, "", config)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> contain_string(
        "    <li><a href=\"%3Cimg%20src%3Dx%20onerror%3D%22alert%281%29%22%3E.txt\">&lt;img src=x onerror=&quot;alert(1)&quot;&gt;.txt</a></li>",
      )
      |> or_fail_with("The name should be percent-encoded in href and escaped")
    }),
    it("encodes a space and a non-ASCII letter in the href", fn() {
      // Arrange
      let root = fresh_directory("listing_unicode")
      let assert Ok(Nil) = write(root <> "/café menu.txt", "x")
      let config =
        default_config()
        |> set_directory_listing()

      // Act
      let response = serve_path(root, "", config)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> contain_string(
        "    <li><a href=\"caf%C3%A9%20menu.txt\">café menu.txt</a></li>",
      )
      |> or_fail_with("The href should hold the UTF-8 bytes percent-encoded")
    }),
    it("escapes markup in the request path of the title", fn() {
      // Arrange
      let root = fresh_directory("listing_hostile_path")
      let config =
        default_config()
        |> set_directory_listing()

      // Act
      let response =
        serve(
          request: create_request(Get, "/a<b>&\"'/"),
          context: Nil,
          services: Nil,
          root: root,
          filepath: "",
          config: config,
        )

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> contain_string("<title>Index of /a&lt;b&gt;&amp;&quot;&#39;/</title>")
      |> or_fail_with("The title should escape the request path")
    }),
  ])
}

// ============================================================================
// Helpers
// ============================================================================

fn serve_path(
  root: String,
  filepath: String,
  config: Config(Nil, Nil),
) -> Response {
  serve(
    request: create_request(Get, "/assets/"),
    context: Nil,
    services: Nil,
    root: root,
    filepath: filepath,
    config: config,
  )
}

fn custom_not_found(_request, _context: Nil, _services: Nil) -> Response {
  response.create_text_response(404, "custom not found")
}

fn default_not_found() -> Response {
  Response(
    status: 404,
    body: Text("<h1>404 Not Found</h1>"),
    headers: [Header("Content-Type", "text/html; charset=utf-8")],
    cookies: [],
    content_type: Some("text/html; charset=utf-8"),
  )
}

/// Returns an empty folder for one test. A folder that an earlier run left
/// without permissions gets them back first, so it can be deleted.
fn fresh_directory(name: String) -> String {
  let path = fixture_root <> "/" <> name
  remove_directory(path)
  let assert Ok(Nil) = create_directory_all(path)
  path
}

fn remove_directory(path: String) -> Nil {
  case is_directory(path) {
    Ok(True) -> delete_directory_tree(path)
    Ok(False) | Error(Enoent) -> Nil
    Error(reason) -> panic as describe_error(reason)
  }
}

fn restore_child_permissions(path: String) -> Result(Nil, FileError) {
  case read_directory(path) {
    Ok(entries) -> restore_each(path, entries)
    Error(error) -> Error(error)
  }
}

fn restore_each(path: String, entries: List(String)) -> Result(Nil, FileError) {
  case entries {
    [] -> Ok(Nil)
    [entry, ..rest] -> set_entry_permissions(path, entry, rest)
  }
}

fn set_entry_permissions(path: String, entry, rest) {
  case set_permissions_octal(path <> "/" <> entry, 0o755) {
    Ok(Nil) -> restore_each(path, rest)
    Error(error) -> Error(error)
  }
}

fn delete_directory_tree(path: String) -> Nil {
  let assert Ok(Nil) = set_permissions_octal(path, 0o755)
  let assert Ok(Nil) = restore_child_permissions(path)
  let assert Ok(Nil) = delete(path)
  Nil
}
