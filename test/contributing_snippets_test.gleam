//// Tests for the snippets shown in docs/contributing/: contributing.md,
//// testing.md and tone-guide.md.

import dream/dream.{route_request}
import dream/http/error.{BadRequest}
import dream/http/request.{Get}
import dream/http/response.{create_binary_response, create_text_response}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/runner.{new, run, silent}
import dream_test/suite.{type TestSuite}
import dream_test/types.{
  type MatchResult, type Status, type TestResult, AssertionFailure,
  CustomMatcherFailure, MatchFailed, MatchOk, Passed, failed, report_tests,
}
import dream_test/unit.{type UnitNode, describe, group, it}
import fixtures/request.{create_request, create_request_with_params} as _
import gleam/list.{map, repeat}
import gleam/option.{Some}
import matchers/extract_body_text.{extract_body_text}
import matchers/extract_response_status.{extract_response_status}
import snippets/contributing_documentation_example
import snippets/contributing_test_naming
import snippets/contributing_testing_assertions
import snippets/contributing_testing_benchmark
import snippets/contributing_testing_entry_point
import snippets/contributing_testing_fixtures
import snippets/contributing_testing_hooks
import snippets/contributing_testing_matcher
import snippets/contributing_testing_standards.{
  focused_tests, get_user_id, unfocused_test,
}
import snippets/contributing_testing_structure
import snippets/contributing_text_matcher.{extract_text}
import snippets/tone_guide_api_reference_avoid.{match_path}
import snippets/tone_guide_api_reference_example
import snippets/tone_guide_code_example.{create_router}

pub fn tests() -> TestSuite {
  describe("contributing snippets", [
    contributing_tests(),
    testing_tests(),
    testing_standards_tests(),
    tone_guide_tests(),
  ])
}

fn contributing_tests() -> UnitNode {
  group("contributing.md", [
    it("test naming snippet tests all pass", fn() {
      // Arrange
      let snippet_tests = contributing_test_naming.tests()

      // Act
      let statuses = run_snippet_tests(snippet_tests)

      // Assert
      statuses
      |> should()
      |> be_equal([Passed, Passed, Passed])
      |> or_fail_with("Expected three passing tests")
    }),
    it("documented function example greets Ada", fn() {
      // Arrange
      let greet_ada = contributing_documentation_example.greet_ada

      // Act
      let response = greet_ada()

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> be_equal("Hello, Ada!")
      |> or_fail_with("Expected the greeting for Ada")
    }),
  ])
}

fn testing_tests() -> UnitNode {
  group("testing.md", [
    it("test structure snippet test passes", fn() {
      // Arrange
      let snippet_tests = contributing_testing_structure.tests()

      // Act
      let statuses = run_snippet_tests(snippet_tests)

      // Assert
      statuses
      |> should()
      |> be_equal([Passed])
      |> or_fail_with("Expected one passing test")
    }),
    it("entry point main runs the tests with no failures", fn() {
      // Arrange
      let main = contributing_testing_entry_point.main

      // Act
      let results = main()

      // Assert
      failed(results)
      |> should()
      |> be_equal(False)
      |> or_fail_with("Expected no failures")
    }),
    it("assertions snippet tests all pass", fn() {
      // Arrange
      let snippet_tests = contributing_testing_assertions.tests()

      // Act
      let statuses = run_snippet_tests(snippet_tests)

      // Assert
      statuses
      |> should()
      |> be_equal(repeat(Passed, 10))
      |> or_fail_with("Expected ten passing tests")
    }),
    it("custom matcher extracts text from a Text body", fn() {
      // Arrange
      let result = MatchOk(create_text_response(200, "hello"))

      // Act
      let extracted = contributing_testing_matcher.extract_body_text(result)

      // Assert
      extracted
      |> should()
      |> be_equal(MatchOk("hello"))
      |> or_fail_with("Expected MatchOk(\"hello\")")
    }),
    it("custom matcher fails for a body that is not Text", fn() {
      // Arrange
      let result =
        MatchOk(create_binary_response(200, <<137, 80, 78, 71>>, "image/png"))

      // Act
      let extracted = contributing_testing_matcher.extract_body_text(result)

      // Assert
      extracted
      |> should()
      |> be_equal(non_text_body_failure())
      |> or_fail_with("Expected the non-text body failure")
    }),
    it("fixtures snippet shows home with the test handler", fn() {
      // Arrange
      let show_home = contributing_testing_fixtures.show_home

      // Act
      let response = show_home()

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> be_equal("test")
      |> or_fail_with("Expected body \"test\"")
    }),
    it("fixtures snippet shows user 42 with the id handler", fn() {
      // Arrange
      let show_user = contributing_testing_fixtures.show_user

      // Act
      let response = show_user()

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> be_equal("id: 42")
      |> or_fail_with("Expected body \"id: 42\"")
    }),
    it("lifecycle hooks snippet tests all pass", fn() {
      // Arrange
      let snippet_tests = contributing_testing_hooks.tests()

      // Act
      let statuses = run_snippet_tests(snippet_tests)

      // Assert
      statuses
      |> should()
      |> be_equal([Passed, Passed])
      |> or_fail_with("Expected two passing tests")
    }),
    it("benchmark snippet test passes", fn() {
      // Arrange
      let snippet_tests = contributing_testing_benchmark.tests()

      // Act
      let statuses = run_snippet_tests(snippet_tests)

      // Assert
      statuses
      |> should()
      |> be_equal([Passed])
      |> or_fail_with("Expected one passing benchmark")
    }),
  ])
}

fn testing_standards_tests() -> UnitNode {
  group("testing.md standards", [
    it("focused tests all pass", fn() {
      // Arrange
      let snippet_tests = focused_tests()

      // Act
      let statuses = run_snippet_node(snippet_tests)

      // Assert
      statuses
      |> should()
      |> be_equal([Passed, Passed])
      |> or_fail_with("Expected two passing tests")
    }),
    it("unfocused test passes", fn() {
      // Arrange
      let snippet_test = unfocused_test()

      // Act
      let statuses = run_snippet_node(snippet_test)

      // Assert
      statuses
      |> should()
      |> be_equal([Passed])
      |> or_fail_with("Expected one passing test")
    }),
    it("nested case matcher extracts text from a Text body", fn() {
      // Arrange
      let result = MatchOk(create_text_response(200, "hello"))

      // Act
      let extracted = extract_text(result)

      // Assert
      extracted
      |> should()
      |> be_equal(MatchOk("hello"))
      |> or_fail_with("Expected MatchOk(\"hello\")")
    }),
    it("flat matcher extracts text from a Text body", fn() {
      // Arrange
      let result = MatchOk(create_text_response(200, "hello"))

      // Act
      let extracted = contributing_testing_standards.extract_body_text(result)

      // Assert
      extracted
      |> should()
      |> be_equal(MatchOk("hello"))
      |> or_fail_with("Expected MatchOk(\"hello\")")
    }),
    it("get_user_id reports the missing id", fn() {
      // Arrange
      let request = create_request(Get, "/users")

      // Act
      let user_id = get_user_id(request)

      // Assert
      user_id
      |> should()
      |> be_equal(Error(BadRequest("Missing required path parameter: id")))
      |> or_fail_with("The missing parameter must be identified")
    }),
    it("show_user returns the error message when the id is missing", fn() {
      // Arrange
      let request = create_request(Get, "/users")

      // Act
      let response = contributing_testing_standards.show_user(request)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> be_equal("Missing required path parameter: id")
      |> or_fail_with("Expected \"Missing required path parameter: id\"")
    }),
    it("show_user returns status 400 when the id is missing", fn() {
      // Arrange
      let request = create_request(Get, "/users")

      // Act
      let response = contributing_testing_standards.show_user(request)

      // Assert
      response
      |> should()
      |> extract_response_status()
      |> be_equal(400)
      |> or_fail_with("Expected status 400")
    }),
    it("show_user returns the user id", fn() {
      // Arrange
      let request =
        create_request_with_params(Get, "/users/42", [
          #("id", "42"),
        ])

      // Act
      let response = contributing_testing_standards.show_user(request)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> be_equal("User 42")
      |> or_fail_with("Expected \"User 42\"")
    }),
  ])
}

fn tone_guide_tests() -> UnitNode {
  group("tone-guide.md", [
    it("match_path example extracts the id", fn() {
      // Arrange
      let match_user_path = tone_guide_api_reference_example.match_user_path

      // Act
      let result = match_user_path()

      // Assert
      result
      |> should()
      |> be_equal(Some([#("id", "123")]))
      |> or_fail_with("Expected Some([#(\"id\", \"123\")])")
    }),
    it("match_path with the bad comment extracts the id", fn() {
      // Arrange
      let pattern = "/users/:id"

      // Act
      let result = match_path(pattern, "/users/123")

      // Assert
      result
      |> should()
      |> be_equal(Some([#("id", "123")]))
      |> or_fail_with("Expected Some([#(\"id\", \"123\")])")
    }),
    it("code example router returns 404 for every path", fn() {
      // Arrange
      let request = create_request(Get, "/")

      // Act
      let response = route_request(create_router(), request, Nil, Nil)

      // Assert
      response
      |> should()
      |> extract_response_status()
      |> be_equal(404)
      |> or_fail_with("Expected status 404")
    }),
  ])
}

fn run_snippet_tests(snippet_tests: TestSuite) -> List(Status) {
  new([snippet_tests])
  |> silent()
  |> run()
  |> report_tests()
  |> map(status_of)
}

fn run_snippet_node(snippet_node: UnitNode) -> List(Status) {
  run_snippet_tests(describe("snippet", [snippet_node]))
}

fn status_of(result: TestResult) -> Status {
  result.status
}

fn non_text_body_failure() -> MatchResult(String) {
  MatchFailed(AssertionFailure(
    operator: "extract_body_text",
    message: "Expected Text body",
    payload: Some(CustomMatcherFailure(
      actual: "Non-text body type",
      description: "Body is not Text",
    )),
  ))
}
