# Testing Guide for Dream Contributors

Testing infrastructure and standards for the Dream web framework.

## Running Tests

```bash
# Everything (unit + integration)
make test

# Unit tests only (core + modules)
make test-unit

# Dream core only
make test-dream

# Integration tests only
make test-integration
```

## Unit Tests

### Framework

Dream uses [dream_test](https://hexdocs.pm/dream_test/), a BDD-style testing
framework with `describe`/`it` blocks and chainable assertions.

### Test Location

| Source | Test |
|--------|------|
| `src/dream/context.gleam` | `test/dream/context_test.gleam` |
| `src/dream/router.gleam` | `test/dream/router_test.gleam` |
| `modules/http_client/src/...` | `modules/http_client/test/...` |

### Test Structure

```gleam
import dream_test/unit.{type UnitTest, describe, it}
import dream_test/assertions/should.{equal, be_ok, or_fail_with, should}

pub fn tests() -> UnitTest {
  describe("a feature", [
    describe("one part of the feature", [
      it("states one behavior", fn() {
        // Arrange
        let input = create_test_input()

        // Act
        let result = function_under_test(input)

        // Assert
        result
        |> should()
        |> equal(expected)
        |> or_fail_with("Expected X")
      }),
    ]),
  ])
}
```

### Entry Point

Tests are registered in `test/dream_test.gleam`:

```gleam
import dream_test/runner.{run_all}
import dream_test/unit.{to_test_cases}
import dream_test/reporter/bdd.{report}
import gleam/io
import gleam/list

import dream/context_test
import dream/router_test
// ... other test modules

pub fn main() {
  [
    to_test_cases("dream/context", context_test.tests()),
    to_test_cases("dream/router", router_test.tests()),
    // ... other modules
  ]
  |> list.flatten
  |> run_all()
  |> report(io.print)
}
```

### Assertions

```gleam
import dream_test/assertions/should.{
  be_empty, be_error, be_false, be_none, be_ok, be_some, be_true,
  contain, contain_string, equal, or_fail_with, should,
}

// All assertions follow the pattern:
value |> should() |> matcher() |> or_fail_with("message")

// Matchers can be chained:
result |> should() |> be_ok() |> equal(expected) |> or_fail_with("msg")
```

### Custom Matchers

Located in `test/matchers/`, one per file:

```gleam
// test/matchers/extract_body_text.gleam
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
    _other -> non_text_body_failure()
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

Located in `test/fixtures/`:

```gleam
// test/fixtures/request.gleam
pub fn create_request(method: Method, path: String) -> Request { ... }
pub fn create_request_with_body(method: Method, path: String, body: String) -> Request { ... }

// test/fixtures/handler.gleam
pub fn test_handler(request, context, services) -> Response { ... }
pub fn id_param_handler(request, context, services) -> Response { ... }
```

### Lifecycle Hooks

```gleam
import dream_test/unit.{describe, it, before_each, after_each, before_all, after_all}
import dream_test/types.{AssertionOk}

describe("tests with setup", [
  before_each(fn() {
    // Runs before each test
    AssertionOk
  }),
  after_each(fn() {
    // Runs after each test
    AssertionOk
  }),
  it("test one", fn() { ... }),
  it("test two", fn() { ... }),
])
```

### Benchmarks

Located in `test/benchmarks/`:

```gleam
// test/benchmarks/router_benchmark.gleam
import dream_test/unit.{type UnitTest, describe, it}
import dream_test/types.{AssertionOk}
import gleam/io

pub fn tests() -> UnitTest {
  describe("router benchmarks", [
    it("100 routes lookup", fn() {
      let router = build_router(100)
      let result = benchmark(fn() { find_route(router, request) }, 10_000)
      
      io.println("[BENCH] 100-routes: " <> format_result(result))
      AssertionOk
    }),
  ])
}
```

**Benchmark Output:** Self-identifying single lines for parallel execution:
```
[BENCH] 100-first: 11815μs total, 1.18μs/lookup (10000 iterations)
```

## Integration Tests

### Technology Stack

- **Cucumber**: BDD framework for Elixir
- **Gherkin**: Human-readable scenarios
- **HTTPoison**: HTTP client
- **Postgrex**: PostgreSQL client

### Location

```
examples/simple/
├── test/integration/
│   ├── features/
│   │   ├── simple.feature
│   │   └── step_definitions/
│   │       └── http_steps.exs
│   ├── cucumber_test.exs
│   └── test_helper.exs
├── mix.exs
└── Makefile
```

### Example Scenario

```gherkin
Feature: Simple Example

  Background:
    Given the server is running on port 3000

  Scenario: GET root returns hello
    When I send a GET request to "/"
    Then the response status should be 200
    And the response should contain "Hello from Dream"
```

### Running Integration Tests

```bash
# All integration tests
make test-integration

# Specific example
cd examples/database && make test-integration

# Specific module
cd modules/mock_server && make test-integration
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

```gleam
// ✅ Good - focused tests
describe("finding a route", [
  it("matches an exact path", fn() { ... }),
  it("reads the params from the path", fn() { ... }),
])

// ❌ Bad - multiple assertions
it("finds route and extracts params", fn() {
  // Two things being tested
})
```

### No Nested Cases

```gleam
// ❌ Bad
case result {
  MatchOk(response) -> {
    case response.body {  // Nested!
      Text(text) -> ...
    }
  }
}

// ✅ Good
case result {
  MatchFailed(failure) -> MatchFailed(failure)
  MatchOk(response) -> extract_from_body(response.body)
}

fn extract_from_body(body) {
  case body {
    Text(text) -> MatchOk(text)
    _other -> failure()
  }
}
```

### Error Handling

Never discard errors:

```gleam
// ❌ Bad
case result {
  Ok(value) -> value
  Error(_) -> default  // Error details lost
}

// ✅ Good
case result {
  Ok(value) -> value
  Error(reason) -> handle_error(reason)
}
```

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

Two jobs on every PR:
1. **unit-tests**: Format check, build, unit tests
2. **integration-tests**: Integration tests with PostgreSQL

### PostgreSQL Service

```yaml
services:
  postgres:
    image: postgres:16-alpine
    ports:
      - 5435:5432
```

### Environment

```bash
DATABASE_URL=postgres://postgres:postgres@localhost:5435/dream_example_database_db
POSTGRES_PORT=5435
```

## Adding Tests

### New Unit Test Module

1. Create test file mirroring source structure
2. Export `tests() -> UnitTest` function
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

```bash
# Run with full output
gleam test

# Check specific module
gleam test --module dream/router_test
```

### Failed Integration Tests

```bash
# Check server logs
tail -f /tmp/test.log

# Verify database
docker-compose exec postgres psql -U postgres -d test_db

# Check ports
lsof -i:3000
```

## Resources

- [dream_test documentation](https://hexdocs.pm/dream_test/)
- [Cucumber Elixir](https://hexdocs.pm/cucumber/)
- [GitHub Actions](https://docs.github.com/en/actions)
