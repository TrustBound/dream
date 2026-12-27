//// Tests for the snippets in the testing, controllers-and-models and
//// file-uploads guides.
////
//// Many testing guide snippets are test modules. These tests run them with
//// the dream_test runner and check the name and status of each result.

import dream/context.{AppContext}
import dream/http/error.{Conflict, Unauthorized}
import dream/http/request.{Get, Post}
import dream/http/response.{create_json_response}
import dream/http/validation.{ValidationError}
import dream_http_client/client
import dream_http_client/recorder.{type Recorder, Playback, mode, start}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/runner.{run, silent}
import dream_test/suite.{type TestSuite}
import dream_test/types.{
  type Status, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
  Passed, report_tests,
}
import dream_test/unit.{type UnitNode, describe, group, it}
import fixtures/request.{create_request_with_params} as test_request
import gleam/bit_array.{from_string}
import gleam/list.{filter_map, map, sort}
import gleam/option.{None, Some}
import gleam/result
import gleam/string.{compare, concat, ends_with, length, repeat}
import simplifile.{create_directory_all, delete_all, read, read_directory, write}
import snippets/controllers_guide_response_helpers.{handle_error}
import snippets/file_uploads_guide_download.{download}
import snippets/file_uploads_guide_file_type.{validate_file_type}
import snippets/file_uploads_guide_image.{upload_image}
import snippets/file_uploads_guide_multiple.{upload_multiple}
import snippets/file_uploads_guide_s3.{save_to_s3}
import snippets/file_uploads_guide_upload.{
  Services, generate_filename, sanitize_filename,
}
import snippets/file_uploads_guide_validation
import snippets/testing_guide_auth_middleware_test
import snippets/testing_guide_before_all
import snippets/testing_guide_before_each
import snippets/testing_guide_examples.{
  arrange_act_assert_test, black_box_tests, chaining_tests,
  created_user_name_test, custom_matcher_tests, one_assertion_tests,
}
import snippets/testing_guide_extract_user_name.{extract_user_name}
import snippets/testing_guide_fixture_usage
import snippets/testing_guide_integration
import snippets/testing_guide_matchers
import snippets/testing_guide_quick_start
import snippets/testing_guide_request_fixture
import snippets/testing_guide_test_module
import snippets/testing_guide_user.{create_user}
import snippets/testing_guide_user_test
import snippets/testing_guide_users_controller_test

pub fn tests() -> TestSuite {
  describe("guide snippets", [
    testing_guide_tests(),
    response_helpers_tests(),
    file_uploads_guide_tests(),
  ])
}

fn testing_guide_tests() -> UnitNode {
  group("testing guide", [
    it("quick start test passes", fn() {
      // Arrange
      let snippet_tests = testing_guide_quick_start.tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([#("accepts a user with a name and an email address", Passed)])
      |> or_fail_with("Quick start test should pass")
    }),
    it("entry point exits with status 0 when its tests pass", fn() {
      // Arrange
      let module = "snippets@testing_guide_entry_point"

      // Act
      let exit_status = run_main_in_new_vm(module)

      // Assert
      exit_status
      |> should()
      |> be_equal(0)
      |> or_fail_with("Entry point should exit with status 0")
    }),
    it("test module pattern test passes", fn() {
      // Arrange
      let snippet_tests = testing_guide_test_module.tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([#("joins lowercase words with dashes", Passed)])
      |> or_fail_with("Test module pattern test should pass")
    }),
    it("basic matcher tests pass", fn() {
      // Arrange
      let snippet_tests = testing_guide_matchers.tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([
        #("finds a word in a text", Passed),
        #("finds an item in a list", Passed),
        #("sees a failure", Passed),
        #("sees a false fact", Passed),
        #("sees a missing value", Passed),
        #("sees a present value", Passed),
        #("sees a success", Passed),
        #("sees a true fact", Passed),
        #("sees an empty list", Passed),
        #("sees two equal values", Passed),
      ])
      |> or_fail_with("Basic matcher tests should pass")
    }),
    it("chaining tests pass", fn() {
      // Arrange
      let snippet_tests = chaining_tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([
        #("accepts a valid email", Passed),
        #("finds a user by ID", Passed),
      ])
      |> or_fail_with("Chaining tests should pass")
    }),
    it("custom matcher usage test passes", fn() {
      // Arrange
      let snippet_tests = custom_matcher_tests()

      // Act
      let results = run_unit_node(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([#("reads the name from a valid user", Passed)])
      |> or_fail_with("Custom matcher usage test should pass")
    }),
    it("custom matcher fails on a validation error", fn() {
      // Arrange
      let validation_result =
        MatchOk(Error([ValidationError("bad", None, None, None)]))

      // Act
      let result = extract_user_name(validation_result, fn(user) { user.name })

      // Assert
      result
      |> should()
      |> be_equal(
        MatchFailed(AssertionFailure(
          operator: "extract_user_name",
          message: "Expected Ok but got validation error",
          payload: Some(CustomMatcherFailure(
            actual: "Error(...)",
            description: "Validation failed",
          )),
        )),
      )
      |> or_fail_with("Custom matcher should fail")
    }),
    it("request fixture sets the body", fn() {
      // Arrange
      let body = "{\"name\":\"Alice\"}"

      // Act
      let request =
        testing_guide_request_fixture.create_request_with_body(
          Post,
          "/users",
          body,
        )

      // Assert
      request.body
      |> should()
      |> be_equal(request.Text(body))
      |> or_fail_with("Fixture should set the body")
    }),
    it("fixture usage test passes", fn() {
      // Arrange
      let snippet_tests = testing_guide_fixture_usage.tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([#("keeps the body of a request", Passed)])
      |> or_fail_with("Fixture usage test should pass")
    }),
    it("before_each tests pass", fn() {
      // Arrange
      let snippet_tests = testing_guide_before_each.tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([
        #("keeps a change to a record", Passed),
        #("keeps a new record", Passed),
      ])
      |> or_fail_with("before_each tests should pass")
    }),
    it("before_all tests pass", fn() {
      // Arrange
      let snippet_tests = testing_guide_before_all.tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([
        #("shows the home page", Passed),
        #("shows the list of users", Passed),
      ])
      |> or_fail_with("before_all tests should pass")
    }),
    it("controller test passes", fn() {
      // Arrange
      let snippet_tests = testing_guide_users_controller_test.tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([#("answers a request for the list", Passed)])
      |> or_fail_with("Controller test should pass")
    }),
    it("middleware tests pass", fn() {
      // Arrange
      let snippet_tests = testing_guide_auth_middleware_test.tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([
        #("lets a signed-in user through", Passed),
        #("refuses a visitor who did not sign in", Passed),
      ])
      |> or_fail_with("Middleware tests should pass")
    }),
    it("model tests pass", fn() {
      // Arrange
      let snippet_tests = testing_guide_user_test.tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([
        #("accepts a complete address", Passed),
        #("refuses an empty address", Passed),
      ])
      |> or_fail_with("Model tests should pass")
    }),
    it("integration test passes", fn() {
      // Arrange
      let snippet_tests = testing_guide_integration.tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([#("keeps a user after the request ends", Passed)])
      |> or_fail_with("Integration test should pass")
    }),
    it("black box tests pass", fn() {
      // Arrange
      let snippet_tests = black_box_tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([
        #("finds a user by ID", Passed),
        #("stores Alice first in the user list", Passed),
      ])
      |> or_fail_with("Black box tests should pass")
    }),
    it("focused tests pass", fn() {
      // Arrange
      let snippet_tests = one_assertion_tests()

      // Act
      let results = run_unit_tests(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([
        #("accepts a user with a name and an email address", Passed),
        #("keeps the name of the user", Passed),
      ])
      |> or_fail_with("Focused tests should pass")
    }),
    it("the chained name assertion passes", fn() {
      // Arrange
      let snippet_tests = created_user_name_test()

      // Act
      let results = run_unit_node(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([#("keeps the new user's name", Passed)])
      |> or_fail_with("The name assertion should pass")
    }),
    it("arrange act assert test passes", fn() {
      // Arrange
      let snippet_tests = arrange_act_assert_test()

      // Act
      let results = run_unit_node(snippet_tests)

      // Assert
      results
      |> should()
      |> be_equal([#("changes every letter to uppercase", Passed)])
      |> or_fail_with("Arrange act assert test should pass")
    }),
    it("create_user rejects an email without @", fn() {
      // Arrange
      let email = "alice.example.com"

      // Act
      let result = create_user("Alice", email)

      // Assert
      result
      |> should()
      |> be_equal(Error("Email must contain @"))
      |> or_fail_with("create_user should reject the email")
    }),
  ])
}

fn response_helpers_tests() -> UnitNode {
  group("api patterns guide: response helpers", [
    it("handle_error hides the Unauthorized message", fn() {
      // Arrange
      let failure = Unauthorized("token expired")

      // Act
      let response = handle_error(failure)

      // Assert
      response
      |> should()
      |> be_equal(create_json_response(401, "{\"error\":\"Unauthorized\"}"))
      |> or_fail_with("handle_error should return 401")
    }),
    it("handle_error escapes quotes in the message", fn() {
      // Arrange
      let failure = Conflict("name \"x\" is taken")

      // Act
      let response = handle_error(failure)

      // Assert
      response
      |> should()
      |> be_equal(create_json_response(
        409,
        "{\"error\":\"name \\\"x\\\" is taken\"}",
      ))
      |> or_fail_with("handle_error should return valid JSON")
    }),
  ])
}

fn file_uploads_guide_tests() -> UnitNode {
  group("file uploads guide", [
    it("upload returns 201 for a valid file", fn() {
      // Arrange
      let directory = create_upload_directory("upload_created")
      let request = multipart_request([#("notes.txt", "text/plain", "hello")])

      // Act
      let response =
        file_uploads_guide_upload.upload(
          request,
          AppContext("test-id"),
          Services(upload_directory: directory),
        )

      // Assert
      response.status
      |> should()
      |> be_equal(201)
      |> or_fail_with("upload should return 201")
    }),
    it("upload saves the file content", fn() {
      // Arrange
      let directory = create_upload_directory("upload_saved")
      let request = multipart_request([#("notes.txt", "text/plain", "hello")])
      let services = Services(upload_directory: directory)
      let _ =
        file_uploads_guide_upload.upload(
          request,
          AppContext("test-id"),
          services,
        )

      // Act
      let contents = read_saved_files(directory)

      // Assert
      contents
      |> should()
      |> be_equal(["hello"])
      |> or_fail_with("upload should save the content")
    }),
    it("upload returns 400 without a multipart body", fn() {
      // Arrange
      let request = test_request.create_request_with_body(Post, "/upload", "x")

      // Act
      let response =
        file_uploads_guide_upload.upload(
          request,
          AppContext("test-id"),
          Services(upload_directory: "tmp/unused"),
        )

      // Assert
      response
      |> should()
      |> be_equal(create_json_response(400, "{\"error\":\"Invalid file\"}"))
      |> or_fail_with("upload should return 400")
    }),
    it("generate_filename keeps the extension", fn() {
      // Arrange
      let original_name = "photo.png"

      // Act
      let filename = generate_filename(original_name)

      // Assert
      #(length(filename), ends_with(filename, ".png"))
      |> should()
      |> be_equal(#(36, True))
      |> or_fail_with("Should be 32 hex characters and .png")
    }),
    it("generate_filename adds no extension when the name has none", fn() {
      // Arrange
      let original_name = "README"

      // Act
      let filename = generate_filename(original_name)

      // Assert
      length(filename)
      |> should()
      |> be_equal(32)
      |> or_fail_with("Should be 32 hex characters only")
    }),
    it("generate_filename sanitizes the extension", fn() {
      // Arrange
      let original_name = "notes.t\"xt"

      // Act
      let filename = generate_filename(original_name)

      // Assert
      ends_with(filename, ".t_xt")
      |> should()
      |> be_equal(True)
      |> or_fail_with("Should replace the quote in the extension")
    }),
    it("sanitize_filename replaces slashes", fn() {
      // Arrange
      let filename = "../etc/passwd"

      // Act
      let sanitized = sanitize_filename(filename)

      // Assert
      sanitized
      |> should()
      |> be_equal(".._etc_passwd")
      |> or_fail_with("Should replace slashes")
    }),
    it("validated upload returns 201 for a PNG", fn() {
      // Arrange
      let directory = create_upload_directory("validation_created")
      let request = multipart_request([#("photo.png", "image/png", "png")])

      // Act
      let response =
        file_uploads_guide_validation.upload(
          request,
          AppContext("test-id"),
          Services(upload_directory: directory),
        )

      // Assert
      response.status
      |> should()
      |> be_equal(201)
      |> or_fail_with("upload should return 201")
    }),
    it("validated upload returns 413 for a file over 10MB", fn() {
      // Arrange
      let content = repeat("a", 10_000_001)
      let request = multipart_request([#("photo.png", "image/png", content)])

      // Act
      let response =
        file_uploads_guide_validation.upload(
          request,
          AppContext("test-id"),
          Services(upload_directory: "tmp/unused"),
        )

      // Assert
      response
      |> should()
      |> be_equal(create_json_response(
        413,
        "{\"error\":\"File too large (max 10MB)\"}",
      ))
      |> or_fail_with("upload should return 413")
    }),
    it("validated upload returns 415 for a text file", fn() {
      // Arrange
      let request = multipart_request([#("notes.txt", "text/plain", "hello")])

      // Act
      let response =
        file_uploads_guide_validation.upload(
          request,
          AppContext("test-id"),
          Services(upload_directory: "tmp/unused"),
        )

      // Assert
      response
      |> should()
      |> be_equal(create_json_response(
        415,
        "{\"error\":\"Unsupported file type\"}",
      ))
      |> or_fail_with("upload should return 415")
    }),
    it("validate_file_type accepts a PDF", fn() {
      // Arrange
      let content_type = "application/pdf"

      // Act
      let result = validate_file_type(content_type)

      // Assert
      result
      |> should()
      |> be_equal(Ok(Nil))
      |> or_fail_with("PDF should be allowed")
    }),
    it("upload_multiple returns 201 for two files", fn() {
      // Arrange
      let directory = create_upload_directory("multiple_created")
      let request =
        multipart_request([
          #("a.txt", "text/plain", "first"),
          #("b.txt", "text/plain", "second"),
        ])

      // Act
      let response =
        upload_multiple(
          request,
          AppContext("test-id"),
          Services(upload_directory: directory),
        )

      // Assert
      response.status
      |> should()
      |> be_equal(201)
      |> or_fail_with("upload_multiple should return 201")
    }),
    it("upload_multiple saves both files", fn() {
      // Arrange
      let directory = create_upload_directory("multiple_saved")
      let request =
        multipart_request([
          #("a.txt", "text/plain", "first"),
          #("b.txt", "text/plain", "second"),
        ])
      let services = Services(upload_directory: directory)
      let _ = upload_multiple(request, AppContext("test-id"), services)

      // Act
      let contents = read_saved_files(directory)

      // Assert
      contents
      |> should()
      |> be_equal(["first", "second"])
      |> or_fail_with("upload_multiple should save both files")
    }),
    it("upload_multiple returns 500 when the directory is missing", fn() {
      // Arrange
      let request = multipart_request([#("a.txt", "text/plain", "first")])

      // Act
      let response =
        upload_multiple(
          request,
          AppContext("test-id"),
          Services(upload_directory: "tmp/file_uploads_guide/missing"),
        )

      // Assert
      response
      |> should()
      |> be_equal(create_json_response(
        500,
        "{\"error\": \"Some files failed\"}",
      ))
      |> or_fail_with("upload_multiple should return 500")
    }),
    it("save_to_s3 returns the file name", fn() {
      // Arrange
      let s3_client = client.new() |> client.recorder(start_s3_recorder())

      // Act
      let result = save_to_s3(s3_client, "report.pdf", "PDF content")

      // Assert
      result
      |> should()
      |> be_equal(Ok("report.pdf"))
      |> or_fail_with("save_to_s3 should return the file name")
    }),
    it("download returns the file content", fn() {
      // Arrange
      let directory = create_upload_directory("download_found")
      let _ = write(directory <> "/report.pdf", "PDF content")
      let request =
        create_request_with_params(Get, "/files/report.pdf", [
          #("filename", "report.pdf"),
        ])

      // Act
      let response =
        download(
          request,
          AppContext("test-id"),
          Services(upload_directory: directory),
        )

      // Assert
      response.body
      |> should()
      |> be_equal(response.Bytes(from_string("PDF content")))
      |> or_fail_with("download should return the content")
    }),
    it("download returns 404 for a missing file", fn() {
      // Arrange
      let directory = create_upload_directory("download_missing")
      let request =
        create_request_with_params(Get, "/files/gone.pdf", [
          #("filename", "gone.pdf"),
        ])

      // Act
      let response =
        download(
          request,
          AppContext("test-id"),
          Services(upload_directory: directory),
        )

      // Assert
      response
      |> should()
      |> be_equal(create_json_response(404, "{\"error\":\"File not found\"}"))
      |> or_fail_with("download should return 404")
    }),
    it("upload_image returns 415 for a text file", fn() {
      // Arrange
      let request = multipart_request([#("notes.txt", "text/plain", "hello")])

      // Act
      let response =
        upload_image(
          request,
          AppContext("test-id"),
          Services(upload_directory: "tmp/unused"),
        )

      // Assert
      response
      |> should()
      |> be_equal(create_json_response(
        415,
        "{\"error\":\"Unsupported image type\"}",
      ))
      |> or_fail_with("upload_image should return 415")
    }),
    it("upload_image returns 500 when the resize fails", fn() {
      // Arrange
      let request = multipart_request([#("photo.png", "image/png", "png")])

      // Act
      let response =
        upload_image(
          request,
          AppContext("test-id"),
          Services(upload_directory: "tmp/unused"),
        )

      // Assert
      response
      |> should()
      |> be_equal(create_json_response(500, "{\"error\": \"Resize failed\"}"))
      |> or_fail_with("upload_image should return 500")
    }),
  ])
}

const multipart_boundary = "dream-guide-boundary"

fn multipart_request(
  files: List(#(String, String, String)),
) -> request.Request {
  let body =
    map(files, multipart_part)
    |> concat()
  request.Request(
    ..test_request.create_request_with_body(
      Post,
      "/upload",
      body <> "--" <> multipart_boundary <> "--\r\n",
    ),
    content_type: Some("multipart/form-data; boundary=" <> multipart_boundary),
  )
}

fn multipart_part(file: #(String, String, String)) -> String {
  let #(filename, content_type, content) = file
  "--"
  <> multipart_boundary
  <> "\r\nContent-Disposition: form-data; name=\"file\"; filename=\""
  <> filename
  <> "\"\r\nContent-Type: "
  <> content_type
  <> "\r\n\r\n"
  <> content
  <> "\r\n"
}

fn create_upload_directory(name: String) -> String {
  let directory = "tmp/file_uploads_guide/" <> name
  let _ = delete_all([directory])
  let _ = create_directory_all(directory)
  directory
}

fn read_saved_files(directory: String) -> List(String) {
  read_directory(directory)
  |> result.unwrap([])
  |> filter_map(fn(name) { read(directory <> "/" <> name) })
  |> sort(compare)
}

fn start_s3_recorder() -> Recorder {
  let assert Ok(s3_recorder) =
    recorder.new()
    |> recorder.directory("test/snippets/file_uploads_guide_recordings")
    |> mode(Playback)
    |> start()
  s3_recorder
}

// ============================================================================
// Helpers
// ============================================================================

fn run_unit_tests(snippet_tests: TestSuite) -> List(#(String, Status)) {
  runner.new([snippet_tests])
  |> silent()
  |> run()
  |> report_tests()
  |> map(fn(result) { #(result.name, result.status) })
  |> sort(fn(left, right) { compare(left.0, right.0) })
}

fn run_unit_node(snippet_node: UnitNode) -> List(#(String, Status)) {
  run_unit_tests(describe("snippet", [snippet_node]))
}

@external(erlang, "testing_guide_snippets_ffi", "run_main_in_new_vm")
fn run_main_in_new_vm(module: String) -> Int
