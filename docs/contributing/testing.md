# Testing Guide for Dream Contributors

Testing infrastructure and standards for the Dream web framework.

## Running Tests

`make test` runs the unit tests and then the integration tests. `make test-dream` runs only `gleam test`.

The unit tests, as the unit job of CI runs them in `scripts/check.sh`:

### Run the unit tests <a href="https://github.com/TrustBound/dream/blob/3.0.0/scripts/check.sh#L9"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
make test-unit
```

The integration tests, as the integration job of CI runs them in `scripts/ci-integration.sh`:

### Run the integration tests <a href="https://github.com/TrustBound/dream/blob/3.0.0/scripts/ci-integration.sh#L11"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
make test-integration
```

## Unit Tests

### Framework

Dream uses [dream_test](https://hexdocs.pm/dream_test/3.0.0/), a BDD-style testing
framework with `describe`/`it` blocks and chainable assertions.

### Test Location

| Source | Test |
|--------|------|
| `src/dream/context.gleam` | `test/dream/context_test.gleam` |
| `src/dream/router.gleam` | `test/dream/router_test.gleam` |

### Test Structure

#### Test a function <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_testing_structure.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/http/error.{InternalServerError, error_to_status_code}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}

pub fn tests() -> TestSuite {
  describe("answering an error", [
    group("choosing a status code", [
      it("answers a server failure with 500", fn() {
        // Arrange
        let database_error = InternalServerError("Database connection failed")

        // Act
        let result = error_to_status_code(database_error)

        // Assert
        result
        |> should()
        |> be_equal(500)
        |> or_fail_with("Expected 500")
      }),
    ]),
  ])
}
```

### Entry Point

Tests are registered in `test/dream_test.gleam`:

#### Run the test modules <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_testing_entry_point.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/context_test
import dream/router_test
import dream_test/reporters/bdd
import dream_test/runner.{results_reporters, run}

// ... other test modules

pub fn main() {
  runner.new([
    context_test.tests(),
    router_test.tests(),
    // ... other modules
  ])
  |> results_reporters([bdd.new()])
  |> run()
}
```

The real `test/dream_test.gleam` also adds `runner.exit_on_failure()` before
`runner.run()`, so that CI sees a failed test. With it, `runner.run()` stops
the BEAM with exit code 1 when a test fails. When all tests pass,
`runner.run()` returns the report, and `gleam test` ends with exit code 0.
The tests run the example above, so it leaves that call out.

### Assertions

#### Assert values <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_testing_assertions.gleam#L3-L52"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/http/error.{NotFound, error_to_status_code}
import dream/http/params.{require_int}
import dream/http/request.{Get}
import dream_test/matchers.{
  be_empty, be_equal, be_error, be_false, be_none, be_ok, be_some, be_true,
  contain, contain_string, or_fail_with, should,
}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import fixtures/request.{create_request_with_params} as _
import gleam/int.{is_even, parse}
import gleam/option.{Some, from_result}

pub fn tests() -> TestSuite {
  describe("assertions", [
    it("checks one value", fn() {
      // All assertions follow the pattern:
      // value |> should() |> matcher() |> or_fail_with("message")

      // Act
      let actual_value = error_to_status_code(NotFound("User not found"))

      // Assert
      actual_value
      |> should()
      |> be_equal(404)
      |> or_fail_with("Expected 404")
    }),
    it("checks a value inside a result", fn() {
      // Arrange
      let request =
        create_request_with_params(Get, "/users/42", [
          #("id", "42"),
        ])

      // Matchers can be chained:

      // Act
      let actual_value = require_int(request, "id")

      // Assert
      actual_value
      |> should()
      |> be_ok()
      |> be_equal(42)
      |> or_fail_with("Expected id 42")
    }),
    other_matcher_tests(),
  ])
}
```

### Custom Matchers

Located in `test/matchers/`, one per file:

#### Extract the body text of a response <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_testing_matcher.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/http/response.{type Response, type ResponseBody, Text}
import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import gleam/option.{Some}

pub fn extract_body_text(result: MatchResult(Response)) -> MatchResult(String) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(response) -> extract_from_body(response.body)
  }
}

fn extract_from_body(body: ResponseBody) -> MatchResult(String) {
  case body {
    Text(text) -> MatchOk(text)
    _non_text_body -> non_text_body_failure()
  }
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
```

**Matcher Rules:**
- One matcher per file
- First parameter is `MatchResult(a)` (for pipe compatibility)
- No nested `case` statements—extract to helper functions
- Return `MatchResult(b)` for chaining

### Fixtures

Located in `test/fixtures/`. `request.gleam` builds requests
(`create_request`, `create_request_with_body`, `create_request_with_params`
and more). `handler.gleam` holds controllers for router tests
(`test_handler`, `id_param_handler` and more). A test uses them like this:

#### Use request and handler fixtures <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_testing_fixtures.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/context.{new_context}
import dream/dream.{route_request}
import dream/http/request.{Get}
import dream/http/response.{type Response}
import dream/router.{EmptyServices, route, router}
import fixtures/handler.{id_param_handler, test_handler}
import fixtures/request.{create_request} as _

pub fn show_home() -> Response {
  let request = create_request(Get, "/")

  router()
  |> route(method: Get, path: "/", controller: test_handler, middleware: [])
  |> route_request(request, new_context("test"), EmptyServices)
}

pub fn show_user() -> Response {
  let request = create_request(Get, "/users/42")

  router()
  |> route(
    method: Get,
    path: "/users/:id",
    controller: id_param_handler,
    middleware: [],
  )
  |> route_request(request, new_context("test"), EmptyServices)
}
```

### Lifecycle Hooks

#### Run code before and after each test <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_testing_hooks.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/http/error.{BadRequest, NotFound, error_to_status_code}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{after_each, before_each, describe, it}

pub fn tests() -> TestSuite {
  describe("tests with setup", [
    before_each(fn() {
      // Runs before each test
      Ok(Nil)
    }),
    after_each(fn() {
      // Runs after each test
      Ok(Nil)
    }),
    it("answers a missing resource with 404", fn() {
      // Act
      let actual_value = error_to_status_code(NotFound("User not found"))

      // Assert
      actual_value
      |> should()
      |> be_equal(404)
      |> or_fail_with("Expected 404")
    }),
    it("answers a bad request with 400", fn() {
      // Act
      let actual_value =
        error_to_status_code(BadRequest("Invalid email format"))

      // Assert
      actual_value
      |> should()
      |> be_equal(400)
      |> or_fail_with("Expected 400")
    }),
  ])
}
```

dream_test also has `before_all` and `after_all`. They run one time for all
the tests in a `describe` or a `group`.

### Benchmarks

Located in `test/benchmarks/`:

#### Time router lookups <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_testing_benchmark.gleam#L3-L30"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream/context.{type AppContext}
import dream/http/request.{type Request, Get}
import dream/router.{type EmptyServices, type Router, find_route, route}
import dream_test/suite.{type TestSuite}
import dream_test/types.{AssertionOk}
import dream_test/unit.{describe, it}
import fixtures/handler.{test_handler}
import fixtures/request.{create_request} as _
import gleam/float.{to_precision}
import gleam/int.{to_float}
import gleam/io.{println}

pub fn tests() -> TestSuite {
  describe("router speed", [
    it("finds a route among 100 routes", fn() {
      // Arrange
      let resource_router = build_router(100)
      let request = create_request(Get, "/resources/99")
      let elapsed = time_lookups(resource_router, request, 10_000)

      // Act
      println("[BENCH] 100-routes: " <> format_result(elapsed, 10_000))

      // Assert
      Ok(AssertionOk)
    }),
  ])
}
```

**Benchmark Output:** Self-identifying single lines for parallel execution:
```text illustration
[BENCH] 100-first: 11815μs total, 1.18μs/lookup (10000 iterations)
```

## Integration Tests

### Technology Stack

- **Cucumber**: BDD framework for Elixir
- **Gherkin**: Human-readable scenarios
- **HTTPoison**: HTTP client
- **Postgrex**: PostgreSQL client

### Location

The `simple` example has these test files. Run the command in `examples/simple`:

#### List the test files <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/simple/test/integration/readme.sh#L80"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
find test/integration mix.exs Makefile -type f | sort
```

#### The test files <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/simple/test/integration/readme_output.txt#L754-L764"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
Makefile
mix.exs
test/integration/cucumber_test.exs
test/integration/features/simple.feature
test/integration/features/step_definitions/http_steps.exs
test/integration/readme.sh
test/integration/readme_http2.sh
test/integration/readme_http2_output.txt
test/integration/readme_output.txt
test/integration/start.sh
test/integration/test_helper.exs
```

- `features/*.feature`: the Gherkin scenarios. `features/step_definitions/http_steps.exs`: the step implementations.
- `cucumber_test.exs` and `test_helper.exs`: the ExUnit entry point and the Cucumber configuration.
- `start.sh`: starts the server as the README says.
- `readme.sh` and `readme_output.txt`: the commands of the README and their expected output. `readme_http2.sh` and `readme_http2_output.txt` do the same over HTTP/2.
- `mix.exs`: the Elixir test dependencies. `Makefile`: the `test-integration` target.

### Example Scenario

#### The scenarios of the simple example <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/simple/test/integration/features/simple.feature#L1-L9"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gherkin
Feature: Simple Example

    Background:
        Given the server is running on port 3000

    Scenario: GET root endpoint returns hello world
        When I send a GET request to "/"
        Then the response status should be 200
        And the response should contain "Hello, World!"
```

### Running Integration Tests

All integration tests:

#### Run the integration tests <a href="https://github.com/TrustBound/dream/blob/3.0.0/scripts/ci-integration.sh#L11"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
make test-integration
```

One example, from the repository root:

#### Run the tests of one example <a href="https://github.com/TrustBound/dream/blob/3.0.0/scripts/test-integration.sh#L13"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
(cd examples/database && make test-integration)
```

### Test Isolation

**Database examples:** Each scenario truncates tables and reseeds data.

**Rate limiter:** Each scenario uses unique IP to avoid interference.

## Test Standards

### Try to Make the Code Fail

No number of tests proves that code works. A test can only show that it fails. So be as hostile to your own code as you can. Assume that it has bugs, and write as many tests as you can think of to make it break.

Before you write the tests, ask how this code can fail. Try each attack that applies:

| Attack | Examples |
| --- | --- |
| Nothing | an empty text, an empty list, zero, a missing field |
| The edges | the smallest and the largest allowed value, then one step past each |
| The wrong thing | letters for a number, broken JSON, bytes that are not UTF-8 |
| Too much | a very long text, a deep tree, a million rows |
| The wrong order | close before open, the same call two times, two calls at the same time |
| A broken world | the database is down, the answer is late, the answer stops halfway |
| A hostile user | SQL in a name, `../` in a path, the id of another user |

**A bug that you find is a success.** Keep its test. Run that test on the old code and see it fail, then fix the code and see it pass. Then attack the code near the bug, and look for the same mistake in other places.

**A test that cannot fail attacks nothing.** Break the code on purpose, and make sure that a test notices.

**Full coverage is the start, not the goal.** Coverage shows that a line ran. It does not show that anybody tried to break it.

### Requirements

| Requirement | Unit Tests | Integration Tests |
|-------------|------------|-------------------|
| External dependencies | ❌ None | ✅ Allowed |
| Speed | Milliseconds | Seconds OK |
| Determinism | Required | Required |
| Cleanup | N/A | Required |

### Naming Convention

A test name states the behavior, not how it is tested. This is the black-box rule for names.

**Why:** the name is then independent of the implementation. You can rewrite the code, or test the same behavior in a different way, and the name is still true. A name changes only when the behavior changes.

**Check:** imagine that you rename the function, change the error type and test the behavior through a different call. If the name must change, it describes the implementation.

| ❌ Describes the implementation | ✅ States the behavior |
| --- | --- |
| `create_user_with_empty_name_returns_error_test` | refuses a user with no name |
| `get_header returns None` | reports a header that is not there |
| `trim returns Ada for two spaces on each side` | ignores spaces around the name |

Leave function names, constructors, error values and internal steps out of the names of `describe`, `group` and `it`. Be exact: `works` and `returns an error` do not say which behavior the test protects.

### One Assertion Per Test

#### Focused tests and a test with two assertions <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_testing_standards.gleam#L25-L85"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn focused_tests() -> UnitNode {
  group("finding a route", [
    it("finds the route of an exact path", fn() {
      // Arrange
      let request = create_request(Get, "/users")

      // Act
      let actual_value = find_route(create_user_router(), request)

      // Assert
      actual_value
      |> should()
      |> be_some()
      |> or_fail_with("Expected a route for /users")
    }),
    it("reads the parameters of a path", fn() {
      // Arrange
      let request = create_request(Get, "/users/42")

      // Act
      let actual_value = find_route(create_user_router(), request)

      // Assert
      actual_value
      |> should()
      |> be_some()
      |> extract_route_params()
      |> be_equal([#("id", "42")])
      |> or_fail_with("Expected the id param")
    }),
  ])
}

// ❌ Bad - multiple assertions
pub fn unfocused_test() -> UnitNode {
  it("finds a route and reads its parameters", fn() {
    // Arrange
    // Two things being tested
    let request = create_request(Get, "/users/42")
    let route_found =
      find_route(create_user_router(), request)
      |> should()
      |> be_some()
      |> or_fail_with("Expected a route for /users/42")

    // Act
    let params_extracted =
      find_route(create_user_router(), request)
      |> should()
      |> be_some()
      |> extract_route_params()
      |> be_equal([#("id", "42")])
      |> or_fail_with("Expected the id param")

    // Assert
    case route_found {
      Ok(AssertionOk) -> params_extracted
      _failure -> route_found
    }
  })
}
```

### No Nested Cases

#### Match a response and delegate body extraction <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_testing_standards.gleam#L87-L93"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
// ✅ Good
pub fn extract_body_text(result: MatchResult(Response)) -> MatchResult(String) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(response) -> extract_from_body(response.body)
  }
}
```

### Error Handling

Never discard errors:

#### Preserve the error and answer a bad request <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_testing_standards.gleam#L96-L106"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn get_user_id(request: Request) -> Result(Int, Error) {
  require_int(request, "id")
}

// ✅ Good
pub fn show_user(request: Request) -> Response {
  case require_int(request, "id") {
    Ok(id) -> create_text_response(200, "User " <> to_string(id))
    Error(reason) -> create_text_response(400, get_error_message(reason))
  }
}
```

`get_user_id` returns a typed error for a missing or invalid id.
This lets the caller distinguish an invalid request from user 0.
`show_user` sends the reason back in a 400 response.

## Coverage

### What's Tested

✅ HTTP methods, status codes, content types
✅ Routing, parameters, wildcards
✅ Streaming request/response
✅ Validation, error handling
✅ Cookies, headers
✅ Middleware chain

### Coverage Requirement

All functions in `src/dream/` must have test coverage. Unreachable private
functions are dead code—delete them.

## CI Integration

### GitHub Actions

Five jobs on every PR:
1. **unit-tests**: `scripts/check.sh`: the format check, the build, the unit tests with line coverage and the check of the code blocks of the docs
2. **integration-tests**: `scripts/ci-integration.sh`: the integration tests of the examples, with PostgreSQL
3. **templates**: `make check-templates`, with the matcha binary that `scripts/install-matcha.sh` installs
4. **docker**: `make test-docker`: builds `examples/deployment` with no network, starts it, and checks that it stops on `SIGTERM`
5. **tasks**: `make test-tasks`: the integration and Cypress tests of `examples/tasks`, with PostgreSQL on port 5437

### PostgreSQL Service

#### The PostgreSQL service <a href="https://github.com/TrustBound/dream/blob/3.0.0/.github/workflows/ci.yml#L175-L186"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```yaml
    services:
      postgres:
        image: postgres:16-alpine
        env:
          POSTGRES_USER: postgres
          POSTGRES_PASSWORD: postgres
          POSTGRES_DB: dream_example_database_db
        ports:
          - 5435:5432
        options: >-
          --health-cmd "pg_isready -U postgres"
          --health-interval 10s
```

### Environment

#### The environment of the integration job <a href="https://github.com/TrustBound/dream/blob/3.0.0/.github/workflows/ci.yml#L227-L230"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```yaml
        env:
          CI: "true"
          PGPASSWORD: postgres
          DATABASE_URL: postgres://postgres:postgres@localhost:5435/dream_example_database_db?sslmode=disable
```

## Adding Tests

### New Unit Test Module

1. Create test file mirroring source structure
2. Export `tests() -> TestSuite` function
3. Register in `test/dream_test.gleam`
4. Run `gleam test` to verify

### New Custom Matcher

1. Create file in `test/matchers/`
2. First param is `MatchResult(a)`
3. Return `MatchResult(b)`
4. No nested cases
5. Import in test files as needed

### New Integration Test

1. Create `.feature` file
2. Implement step definitions
3. Add to `mix.exs` deps
4. Add Makefile target
5. Add to CI workflow

## Debugging

### Failed Unit Tests

Run the unit tests as CI does. The output names each failed test with its group, and shows the expected and the actual value:

#### Run the unit tests <a href="https://github.com/TrustBound/dream/blob/3.0.0/scripts/check.sh#L9"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
make test-unit
```

### Failed Integration Tests

```bash illustration
# Check server logs
tail -f /tmp/simple_http1_test.log

# Verify database (in examples/database)
docker-compose exec postgres psql -U postgres -d dream_example_database_db

# Check ports
lsof -i:3000
```

## Resources

- [dream_test documentation](https://hexdocs.pm/dream_test/3.0.0/)
- [Cucumber Elixir](https://hexdocs.pm/cucumber/)
- [GitHub Actions](https://docs.github.com/en/actions)


## Test the example applications

From the checkout root, run `make test-example-contracts` for every example,
or `sh scripts/check-example-contracts.sh database tasks` for selected apps.
Use an Erlang and Gleam installation matching the README, plus Docker for
the database and search examples. Keep the ports on the example servers
free. The runner starts its own PostgreSQL on loopback ports 5435 and 5437
and OpenSearch on 9200, then stops just those containers when it exits.

The runner executes each example in turn. A server that blocks on listen
or exits on invalid configuration runs in its own VM. The HTTP checks
start an actual listener and observe its response. Run the HTTP/1.1 and
HTTP/2 scenarios separately with the integration targets.
