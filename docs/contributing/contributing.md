# Contributing to Dream

Thanks for your interest in contributing! Dream is a community project and we welcome contributions.

## Philosophy

Before contributing, understand Dream's core philosophy:

- **Library, not framework** - Provide building blocks, not opinions
- **Explicit over implicit** - No magic, no hidden behavior
- **Simple over clever** - Code should be obvious
- **Type-safe** - Leverage Gleam's type system fully
- **No closures** - All dependencies explicit

Read [Design Principles](../reference/design-principles.md) for the full picture.

## Code Style

Follow the [Naming Conventions](../reference/naming-conventions.md):

- Functions: `{verb}_{noun}` pattern
- No module name prefixes
- Full words, no abbreviations (except standard ones like `id`, `http`, `json`)
- Builder pattern for configuration

Run `gleam format` before committing. CI checks the format with this line of `scripts/check.sh`:

### Check the format <a href="https://github.com/TrustBound/dream/blob/3.0.0/scripts/check.sh#L7"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
gleam format --check
```

## Testing

All code must have tests. Dream requires **100% line coverage** of `src/dream/`.

`make test-unit` (or `gleam test`) measures it. The test entry point, `test/dream_test.gleam`, turns on the line coverage of `dream_test`. After the test results, it prints a coverage table with the lines that did not run, and it writes `build/coverage/lcov.info` and `build/coverage/coverage.json`. The run fails when coverage of `src/` is below 100%, also when every test passes. CI runs the same command. Coverage needs Erlang/OTP 27 or later with the JIT.

### Unit Tests

- Black box testing only (test public interfaces)
- No external dependencies (no database, network, files)
- Fast (milliseconds)
- Deterministic (same result every time)

See [Testing Guide](../guides/testing.md) for details.

### Running Tests

CI runs the unit tests with this line of `scripts/check.sh`:

#### Run the unit tests <a href="https://github.com/TrustBound/dream/blob/3.0.0/scripts/check.sh#L9"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
make test-unit
```

### Test Naming

Dream's tests use [dream_test](https://hexdocs.pm/dream_test/3.0.0/), not `_test` functions. A test name states the behavior, not how it is tested. This is the black-box rule for names.

**Why:** the name is then independent of the implementation. You can rewrite the code, or test the same behavior in a different way, and the name is still true. A name changes only when the behavior changes.

| ❌ Describes the implementation | ✅ States the behavior |
| --- | --- |
| `create_user_with_empty_name_returns_error_test` | refuses a user with no name |
| `get_header returns None` | reports a header that is not there |
| `trim returns Ada for two spaces on each side` | ignores spaces around the name |

Leave function names, constructors, error values and internal steps out of the names of `describe`, `group` and `it`. Be exact: `works` and `returns an error` do not say which behavior the test protects.

See [Naming Convention](testing.md#naming-convention) in the testing guide for a way to check a name. Two examples:

#### Name a test for what a client sees <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_test_naming.gleam#L16-L29"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
fn to_status_code_tests() -> UnitNode {
  group("choosing a status code", [
    it("answers a missing resource with 404", fn() {
      // Act
      let actual_value = error_to_status_code(NotFound("User not found"))

      // Assert
      actual_value
      |> should()
      |> be_equal(404)
      |> or_fail_with("Expected 404")
    }),
  ])
}
```

Example:

#### Name the tests of one behavior <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_test_naming.gleam#L31-L55"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
fn message_tests() -> UnitNode {
  group("telling the client what went wrong", [
    it("keeps the reason of a bad request", fn() {
      // Act
      let actual_value = get_error_message(BadRequest("Invalid email format"))

      // Assert
      actual_value
      |> should()
      |> be_equal("Invalid email format")
      |> or_fail_with("Expected the BadRequest message")
    }),
    it("keeps the reason of a server failure", fn() {
      // Act
      let actual_value =
        get_error_message(InternalServerError("Database connection failed"))

      // Assert
      actual_value
      |> should()
      |> be_equal("Database connection failed")
      |> or_fail_with("Expected the InternalServerError message")
    }),
  ])
}
```

## Documentation

All public functions must have documentation comments:

### Document a public function <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_documentation.gleam#L5-L21"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
/// Creates a plain-text response that greets a person by name.
///
/// ## Example
///
/// ### Greet a person <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/contributing_documentation_example.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/response.{type Response}
/// import snippets/contributing_documentation.{create_greeting_response}
///
/// pub fn greet_ada() -> Response {
///   create_greeting_response("Ada")
/// }
/// ```
pub fn create_greeting_response(name: String) -> Response {
  create_text_response(200, "Hello, " <> name <> "!")
}
```

Include:
- Brief description of what the function does
- Example usage with imports
- Any important notes or caveats

### Code Blocks in READMEs and Guides

Every Gleam code block in a README, guide or reference page comes from a snippet file that the tests compile and run. A code block with no tested snippet can be wrong, and nobody finds out until a reader tries it.

1. Write the code in `test/snippets/<name>.gleam`.
2. Run it from `test/snippets_test.gleam`, so that the tests fail when the snippet breaks.
3. Copy the code into the doc.
4. Give the code block a heading, and put a "tested snippet" badge at the right of the heading. The badge links to the snippet file at the release tag of the version you are writing for, for example `blob/3.0.0/`. Each published version then links to its own code, and the link keeps working when a snippet moves later.

```markdown
### JSON APIs <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/readme_json_api.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
```

Use the full GitHub URL, not a relative path. HexDocs and Hex show the README without the repository, so a relative link goes nowhere.

Each example in the root `README.md` has a second badge, the guide badge. It links to the docs section that shows the same example, so a reader can go from the short README example to its full explanation. Put the tested snippet badge first, then one space, then the guide badge, all on the heading line:

```markdown
### JSON APIs <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/readme_json_api.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream/blob/3.0.0/docs/guides/api-patterns.md#return-a-user-as-json-"><img align="right" alt="Guide: Grow a JSON API" title="Guide: Grow a JSON API" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>
```

The check makes sure of these things for a guide badge:

- The link is a `blob` link of this repository, at the tag of the `version` in `gleam.toml`.
- The link goes to a `.md` file under `docs/`. The `guides` setting in `[tools.dream_snippets]` sets this directory.
- The file exists, and the link ends with `#<anchor>`. The anchor is the GitHub anchor of a heading in that file: the heading text in lowercase, with each character removed that is not a letter, a digit, a space, a hyphen or an underscore, and each space changed to a hyphen. The space between the heading text and its badge also becomes a hyphen, so the anchor of a heading with a badge ends with a hyphen: `### Return a user as JSON` with a badge has the anchor `return-a-user-as-json-`.
- The docs file shows the same example, with a tested snippet badge that links to the same snippet file. The line range can be different.

Only the root README has guide badges. A heading in a guide, the changelog, the release notes or a doc comment has only the tested snippet badge. When you add an example to the README, add it to a docs page first, then link the guide badge to that section.

A code block can be a whole snippet file, or a range of lines from one. For an excerpt, the badge link ends in a GitHub line range, for example `https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/naming_create.gleam#L8-L10`. The block shows those lines byte for byte, with the same indent. The snippet file around the excerpt still compiles and has a test.

An example of what not to do is real Dream code too. It compiles and runs in a tested snippet. Don't show a function that doesn't exist, and don't put Gleam code in a `text` block or in prose to get past the check. The text next to the block says why the code is bad.

Examples in doc comments (`///`) are code blocks too. HexDocs shows them to every reader, so each one comes from a tested snippet in the same way, with a heading and the badge inside the comment, directly above the example.

When you find a code block that doesn't follow this, change it in the same pull request.

Release notes and changelog entries follow this rule from version 3.0.0 on. The check reads `releases/release-<version>.md` when the version in the file name is 3.0.0 or later, and the `## [Unreleased]` section and the `## [<version>]` sections for 3.0.0 or later in `CHANGELOG.md`. It skips older notes and older changelog sections. They show code that was right for their own version.

Each Dream module, such as `dream_ets`, lives in its own repository and has its own snippet check. The badges in a module README link at that repository and at the version tag of the module, for example `https://github.com/TrustBound/dream_ets/blob/3.0.0/test/snippets/basic_operations.gleam`.

An upgrade guide shows how code changed. The old code does not compile on the new version, so it cannot be a tested snippet. Show each change as a `diff` block instead. The block is an excerpt of the real git diff of one file in this repository, between the last release tag and the new version:

1. Find a file in the repository that made the change, for example with `git diff 2.4.1 -- examples/ src/ test/snippets/`.
2. Copy the `--- a/<path>` and `+++ b/<path>` lines, then the diff lines that show the change. Keep the `-`, `+` and space at the start of each line. You can keep or leave out the `@@` hunk headers. Lines with no hunk header between them must come from one hunk, in order, with no line left out.
3. Give the block a heading, and put a "tested diff" badge at the right of the heading. The badge links to the file in GitHub's compare view. The link names the old tag, the new tag (the `version` in `gleam.toml`), and the anchor `#diff-` followed by the SHA-256 hex digest of the file's path. Get the digest with `printf '%s' <path> | shasum -a 256`.

```markdown
#### Read a stream from `request.body` <a href="https://github.com/TrustBound/dream/compare/2.4.1...3.0.0#diff-96161bd1d29b10b5817d71e3db6be67d9a8494e6ea36bc113379cb3b2743ce32"><img align="right" alt="Tested diff" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-diff-lightgreen.svg?style=flat-square"></a>
```

Don't write a "before" by hand. When no file in the repository made the change, show the new code as a tested snippet, and name the old form in inline code in the text next to it.

Run the check by hand from the repository root. CI runs it with this line of `scripts/check.sh`:

#### Check the docs <a href="https://github.com/TrustBound/dream/blob/3.0.0/scripts/check.sh#L10"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
make check-snippets
```

It runs `gleam run -m dream_snippets`. The check is the [`dream_snippets`](https://github.com/TrustBound/dream_snippets) package, a dev dependency of Dream. Its settings are in the `[tools.dream_snippets]` table of `gleam.toml`. The check reads `README.md`, `SECURITY.md`, each `.md` file in `docs/` and `examples/`, and the doc comments in `src/`. It also reads the release notes and changelog sections from 3.0.0 on. It does not use the network. For a `diff` block it runs `git diff <old tag> -- <path>`, so it needs the release tags in your clone. It fails when:

- a Gleam code block has no heading with the badge directly above it (one blank line between is allowed)
- the badge is not in the exact format shown above
- the badge links to another repository or host
- the tag in the link is not the `version` in `gleam.toml`
- the linked file does not exist
- the line range is malformed, reversed, or past the end of the file
- the code block is not the same as the linked file or line range
- the code block uses the old `🧪 Tested source` line
- a README example has no guide badge, or the guide badge is not in the exact format or place
- the guide badge does not link to a heading in a `.md` file under `docs/` at the release tag, or that file does not show the same snippet
- a heading outside the README has a guide badge
- a code fence with another language, or with no language, holds Gleam code
- a `diff` block has no heading with the tested diff badge, or the badge is not in the exact format
- the diff badge link is not a compare link in this repository, its new tag is not the `version` in `gleam.toml`, or its anchor is not the digest of the path in the block
- the old tag is not in your clone (run `git fetch --tags`, because a shallow clone has no tags)
- the file has no diff between the old tag and the working tree, or a line of the block is not in that diff in that place

Every other code block is proven too, in the way that fits its kind:

- **A command block** (`bash`, `sh`, `shell`, `console`) is a copy of lines of a script that CI or a test runs, such as `scripts/check.sh`, `scripts/test-integration.sh`, or the `test/integration/start.sh` and `test/integration/readme.sh` of an example. Its heading has the tested snippet badge, linked to the lines. A block whose lines are only `gleam add` or `gleam deps update` of `dream` or its dependencies needs no badge.
- **An output block** (`text`) is a copy of an output file, with the badge. A test compares that file with the real output. The integration run of an example compares the output of its `test/integration/readme.sh` with its `test/integration/readme_output.txt` (see `integration/run-scenarios.sh`).
- **A file block** (any other language: `toml`, `yaml`, `makefile`, `sql`, `dockerfile`, `javascript`, `gherkin`, and so on) is a copy of a real file, or of a line range, that a test or CI uses, with the badge. A `toml` block of only `[dependencies]` and a `dream = ">= 3.0.0 and < 4.0.0"` line needs no badge.
- **An illustration** is a block that nothing can run, such as a folder tree, a diagram, or a command against the reader's own accounts. Mark it with `illustration` after the language, as in ```` ```text illustration ````. Keep these few.

The badge of a file, command or output block links to a path of the `tested_files` list in `[tools.dream_snippets]`. The list names the files and folders that the tests and CI use. The check also fails when:

- a file, command or output block has no heading with the badge, and is not a `gleam add` block or a `dream` dependency block
- the badge links to a file that is not under a `tested_files` path, or the block is not the same as the linked file or line range
- a `gleam add` or `gleam deps update` line names a package that is not a dependency of `dream`
- a code fence has no language
- an illustration holds a line that looks like Gleam code

It prints each problem as `file:line: reason`, then a summary line, such as `565 blocks and 7 diff blocks checked in 86 files, 0 problems; 46 file blocks, 75 command blocks and 10 output blocks checked; 59 illustration blocks`. `make check`, the pre-commit hook, CI and the publish workflows also run it.

### Contributing to Documentation

For writing or improving user-facing documentation (guides, tutorials, examples), see the [Documentation Contributing Guide](index.md). It covers:

- Voice and tone guidelines
- Documentation structure
- Testing documentation
- Review process

Each guide in `docs/guides/` starts with a breadcrumb line above its title, so a reader can go back:

`[README](https://hexdocs.pm/dream/3.0.0/) > [Guides](https://hexdocs.pm/dream/3.0.0/guides/index.html) > <the title of the guide>`

## Pull Request Process

1. **Fork the repository**

2. **Create a feature branch**
   ```bash illustration
   git checkout -b feature/your-feature-name
   ```

3. **Make your changes**
   - Write code
   - Write tests
   - Write documentation
   - Run `gleam format`

4. **Verify everything works**

   `make check` runs `scripts/check.sh`, the same checks as CI:

   ### The checks of CI <a href="https://github.com/TrustBound/dream/blob/3.0.0/scripts/check.sh#L7-L10"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

   ```bash
   gleam format --check
   gleam build
   make test-unit
   make check-snippets
   ```

5. **Commit with clear messages**
   ```bash illustration
   git commit -m "feat: add middleware chaining support"
   ```

   Use conventional commits:
   - `feat:` - New feature
   - `fix:` - Bug fix
   - `docs:` - Documentation only
   - `refactor:` - Code change that neither fixes a bug nor adds a feature
   - `test:` - Adding or updating tests
   - `chore:` - Maintenance tasks

6. **Push and create PR**
   ```bash illustration
   git push origin feature/your-feature-name
   ```

7. **Wait for review**
   - Address feedback
   - Keep PR scope focused
   - Be patient and respectful

## What to Contribute

### Good First Issues

Look for issues labeled `good-first-issue`. These are specifically chosen for newcomers.

### Bug Reports

Found a bug? Open an issue with:
- What you expected to happen
- What actually happened
- Minimal code to reproduce
- Your environment (Gleam version, OS)

### Feature Requests

Have an idea? Open an issue describing:
- The problem you're trying to solve
- Your proposed solution
- Why it fits Dream's philosophy
- Example API/usage

We may say no if it doesn't align with Dream's goals. That's okay.

### Documentation

Documentation improvements are always welcome:
- Fix typos
- Clarify confusing sections
- Add examples
- Improve organization

## Project Structure

The folders of Dream's source. Run the command in the root of the repository:

### List the source folders <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/simple/test/integration/readme.sh#L85"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```bash
find src/dream -type d | sort
```

### The source folders <a href="https://github.com/TrustBound/dream/blob/3.0.0/examples/simple/test/integration/readme_output.txt#L765-L773"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```text
src/dream
src/dream/controllers
src/dream/http
src/dream/internal
src/dream/internal/routing
src/dream/routing
src/dream/servers
src/dream/servers/mist
src/dream/services
```

- `src/dream/http/`: request, response, headers, cookies, params, validation.
- `src/dream/routing/`: the route trie and the path parser.
- `src/dream/controllers/`: the static file controller.
- `src/dream/servers/mist/`: the server adapter.
- `src/dream/services/`: the broadcaster.
- `src/dream/internal/`: code that the modules share, not for apps.

The other folders of the root:

- `test/`: `test/dream/` mirrors `src/`, and `test/snippets/` holds the tested code of the docs.
- `docs/`: the documentation. `docs/guides/` holds the task guides, and `docs/reference/` the technical reference.
- `examples/`: working example applications. Each is its own Gleam project.
- `integration/`: the runner and the HTTP client of the examples' integration tests.
- `scripts/`: what CI runs.

## Publishing (Maintainers Only)

Dream is published to Hex.pm. Only maintainers can publish. See the [Publishing Strategy](publishing.md).

### Dream Modules

Each Dream module has its own repository and its own releases, for example [dream_http_client](https://github.com/TrustBound/dream_http_client). The [Publishing Strategy](publishing.md#modules) lists them. Release a module from its own repository.

### Semantic Versioning

Dream follows [Semantic Versioning](https://semver.org/):

- **MAJOR** (1.0.0 → 2.0.0) - Breaking changes
- **MINOR** (1.0.0 → 1.1.0) - New features (backward compatible)
- **PATCH** (1.0.0 → 1.0.1) - Bug fixes (backward compatible)

## Code of Conduct

Be respectful. Be professional. Be kind.

We're all here to build something useful. Treat others how you'd want to be treated.

- ✅ Constructive criticism
- ✅ Helping newcomers
- ✅ Assuming good intent

- ❌ Personal attacks
- ❌ Harassment
- ❌ Disrespectful behavior

Violations will result in removal from the project.

## Questions?

- Open an issue for feature discussions
- Check existing issues before opening new ones
- Be patient - maintainers are volunteers

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

**Thank you for contributing to Dream!**

