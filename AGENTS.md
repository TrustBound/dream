# Instructions for coding agents that work on Dream

This file is for an agent that changes the Dream repository itself. To build an app with Dream, use the template in [`docs/agents/AGENTS.md`](https://github.com/TrustBound/dream/blob/3.0.0/docs/agents/AGENTS.md) instead.

The docs of this repository are the source of truth. This file only points at them. When this file and a doc do not agree, the doc is correct: tell the maintainers, and change this file in the same pull request.

## What Dream is

Dream is a web toolkit for Gleam on the BEAM. It is a library, not a framework: it gives explicit pieces (router, middleware, controllers, context, services, server) and the app connects them in its `main`. Read [Design principles](docs/reference/design-principles.md) before you change an API.

| Path | What it holds |
|:---|:---|
| `src/dream/` | The package. `http/` (request, response, headers, cookies, params, validation, errors), `routing/` (route trie, path parser), `controllers/` (static files), `servers/mist/` (server adapter, SSE, WebSockets), `services/` (broadcaster), `internal/` (shared code, not for apps) |
| `test/dream/` | Unit tests. The tree mirrors `src/dream/` |
| `test/snippets/` | The tested code of every doc code block |
| `test/fixtures/`, `test/matchers/` | Request and handler fixtures, custom matchers (one matcher in each file) |
| `test/dream_test.gleam` | The test entry point. It lists every test module and turns on line coverage |
| `docs/guides/` | Task guides. Each one is a HexDocs page at `https://hexdocs.pm/dream/3.0.0/guides/<name>.html` |
| `docs/reference/`, `docs/concepts/` | Technical reference and concepts |
| `docs/contributing/` | Contributor rules: [contributing](docs/contributing/contributing.md), [testing](docs/contributing/testing.md), [publishing](docs/contributing/publishing.md), [tone](docs/contributing/tone-guide.md) |
| `examples/` | Example apps. Each one is its own Gleam project with its own tests |
| `integration/` | The runner and HTTP client of the integration tests of the examples |
| `scripts/`, `Makefile`, `.github/workflows/ci.yml` | What CI runs |
| `CHANGELOG.md`, `releases/` | The changelog and the release notes |

Dream modules (for example `dream_http_client`, `dream_postgres`, `dream_ets`) live in their own repositories. Do not add module code to this repository.

## Do not guess

1. Before you change an area, read the guide, the reference page and the source for that area. The table in [Where to look first](#where-to-look-first) names them.
2. Do not invent an API. Before you call a function, find it in `src/`. For a dependency, read its HexDocs at the version that `manifest.toml` locks, for example `https://hexdocs.pm/dream_test/3.0.0/`.
3. Do not invent a rule, a command or a test result. Run the command and read its full output.
4. If the fact that you need is not in your context, in the docs or in the source, stop and ask. Do not fill the gap with a likely answer.
5. If a doc and the code do not agree, report it. Do not pick one in silence.

## Coding standards

Sources: [contributing.md](docs/contributing/contributing.md), [naming-conventions.md](docs/reference/naming-conventions.md), [design-principles.md](docs/reference/design-principles.md), [architecture.md](docs/reference/architecture.md), [contributing/testing.md](docs/contributing/testing.md).

- **Names.** A function name is `{verb}_{noun}`. Do not put the module name in the function name: the module is the namespace. Use full words (`request`, not `req`). Only domain abbreviations such as `id`, `http`, `json`, `url`, `html` and `xml` are permitted. The builder functions of a configuration are the exception (see naming-conventions.md, "Configuration").
- **Explicit over implicit.** No global state, no magic configuration, no hidden behavior.
- **No closures for dependencies.** A function gets each dependency as a parameter, from `Services`, or from a `Dependencies` type for SSE and WebSocket handlers.
- **No nested `case`.** Put the inner `case` in a named helper function, or use a flat `use` chain.
- **Errors are values.** Return `Result(success, error)`. Never discard an error with `Error(_)`: bind it and handle it.
- **No `panic` and no `let assert` in `src`.** Return a `Result`, or make the wrong state impossible with types. For example, `dream.get_server` takes the one value `RisksUnderstood`, not a `Bool`.
- **Builders.** Configure with the builder pattern, one step for each setting.
- **Middleware is per route.** There is no global middleware list.
- **Scopes.** Group routes with `router.scope(path: "/members", with: require_member, routes: member_routes())`. `with` has the middleware shape, but its `next` can take another context type (for example `Context` to `MemberContext`). It runs before the route's own middleware. Use `path: ""` for a group with no prefix. Give each path parameter a name that is not used again in the prefix plus the route path.
- **Context and services.** Context is per request. Services are for the whole app.
- **Doc comments.** Each public function has a `///` doc comment with a short description and an example. The example is a tested snippet with a heading and a badge, as in [Code Blocks in READMEs and Guides](docs/contributing/contributing.md#code-blocks-in-readmes-and-guides).
- **Simple over clever.** Abstract when you have three examples, not one.
- **Format.** Run `gleam format`. CI fails on code that is not formatted.

## Testing standards

Sources: [contributing/testing.md](docs/contributing/testing.md), [guides/testing.md](docs/guides/testing.md), [contributing.md](docs/contributing/contributing.md) ("Testing"), and the [dream_test documentation](https://hexdocs.pm/dream_test/3.0.0/).

- Use [dream_test](https://hexdocs.pm/dream_test/3.0.0/), with `describe` or `group` and `it`. Do not write `_test` functions.
- Name each `describe`, `group` and `it` for the behavior, not for how it is tested: no function names, constructors or error values. For example `it("answers a missing resource with 404", ...)`.
- Try to make the code fail: test nothing, the edges, the wrong thing, too much, the wrong order, a broken world and a hostile user.
- Write each test as Arrange, Act, Assert, with a blank line between the three parts.
- Put one assertion in each `it`. Do not throw away the result of a matcher with `let _ =`.
- Assert with the pipe form: `value |> should() |> be_equal(expected) |> or_fail_with("message")`.
- Test the public functions only (black box). A private function that no public function reaches is dead code: delete it.
- A unit test has no database, no network and no files. It is fast and deterministic. A test that needs a real service is an integration test.
- Line coverage of `src/` must be 100%. `gleam test` measures it and fails below 100%, also when every test passes.
- Add a new test module to `test/dream_test.gleam`, or it does not run.
- Put a custom matcher in `test/matchers/`, one in each file. Its first parameter is a `MatchResult(a)`.
- Stop every server that a test starts with `start_with_handle`, also when an assertion fails. Give each server test its own port.
- Never sleep to wait for a result. Wait for a message, a monitor, or a call with a timeout. See [Sleep in a test](https://hexdocs.pm/dream/3.0.0/guides/beam.html#sleep-in-a-test) in the BEAM guide.

## The docs are proven

Every code block in `README.md`, `SECURITY.md`, the `.md` files of `docs/` and `examples/`, the doc comments of `src/`, and the changelog and release notes from 3.0.0 on, is checked. The rules are in [Code Blocks in READMEs and Guides](docs/contributing/contributing.md#code-blocks-in-readmes-and-guides). In short:

- A Gleam block is a byte-for-byte copy of a file in `test/snippets/`, or of a line range of it. A test in `test/` runs that file.
- The block has a heading with the "tested snippet" badge. The badge links to the file at the release tag, for example `https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/<name>.gleam#L8-L10`.
- A command, output or file block is a copy of a file that a test or CI uses (the `tested_files` list in `gleam.toml`), with the same badge.
- An upgrade guide shows a change as a `diff` block from the real git diff, with the "tested diff" badge.
- A block that nothing can run is an illustration: ```` ```text illustration ````. Keep these few. Never put Gleam code in one.
- Every code fence has a language.
- Do not write a function in a doc that does not exist. When you find a block that breaks these rules, fix it in the same pull request.

## BEAM practices

Read [The BEAM for Dream developers](https://hexdocs.pm/dream/3.0.0/guides/beam.html) and [Why the BEAM?](docs/reference/why-beam.md). These rules come from Dream's own docs:

- Each connection runs in its own process, and the requests on one keep-alive connection share it. Do not keep request state in a shared place. Put shared state (caches, rate limits, pools) in a supervised process or in ETS, and reference it from `Services` ([architecture.md](docs/reference/architecture.md), "Singleton / Global Services").
- Each SSE or WebSocket connection is one actor. Do not do slow work in `on_message`: give it to another process and send the result back as a custom message ([websockets guide](https://hexdocs.pm/dream/3.0.0/guides/websockets.html), "Common pitfalls"). Start timers and subscriptions in `on_init`, not in the controller ([SSE guide](https://hexdocs.pm/dream/3.0.0/guides/sse.html)).
- Do not start a production app with `gleam run`. It does not pass `SIGTERM` to the VM. Use the `entrypoint.sh` of `gleam export erlang-shipment` ([operating guide](https://hexdocs.pm/dream/3.0.0/guides/operating.html), [deployment guide](https://hexdocs.pm/dream/3.0.0/guides/deployment.html)).
- Do not call `listen` in a test. It never returns. Use `start_with_handle`, and stop the handle.

## Commands

Run these from the repository root before each commit. They are what CI runs.

| Step | Command | Needs |
|:---|:---|:---|
| Format | `gleam format`, then `gleam format --check` | Gleam |
| All unit checks of CI | `make check` (format check, build, unit tests with the 100% coverage gate, docs check) | Gleam, Erlang/OTP 27 or later with the JIT |
| Unit tests only | `make test-unit` | as above |
| Docs check only | `make check-snippets` | the release tags in your clone (`git fetch --tags`) |
| Integration tests of the examples | `make test-integration`, or `(cd examples/<name> && make test-integration)` | PostgreSQL on port 5435 (`make setup-integration-dbs`), Elixir |
| Template modules | `make check-templates` | the `matcha` binary |
| Docker image | `make test-docker` | Docker, port 3000 free |
| Tasks example | `make test-tasks` | Docker, `matcha`, Node.js |

- Run `make check` for every change. Run the integration, template, Docker and tasks checks when your change touches the examples, the templates, the deployment example or the server.
- Use a `Makefile` target when one exists.
- `make install-hooks` installs the pre-commit hook. It checks the format, builds Dream and each example, and runs the docs check.
- Do not publish to Hex. Only maintainers publish ([publishing.md](docs/contributing/publishing.md)).

## Commits and pull requests

From [CONTRIBUTING.md](CONTRIBUTING.md) and [contributing.md](docs/contributing/contributing.md):

- Name the branch `feature/<name>` or `fix/<name>`.
- Use conventional commits: `feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`.
- Keep each pull request on one subject. Make sure that CI passes.
- Change the docs with the code: guides and HexDocs for a new feature, every reference for an API change, the upgrade guide for a breaking change.

## Where to look first

| Task | Read first |
|:---|:---|
| Any change | [Design principles](docs/reference/design-principles.md), [contributing.md](docs/contributing/contributing.md) |
| Name a function or a variable | [Naming conventions](docs/reference/naming-conventions.md) |
| Router, routes, middleware | [Routing guide](docs/guides/routing.md), [architecture.md](docs/reference/architecture.md), `src/dream/router.gleam`, `src/dream/routing/` |
| Request data, params, validation | [Request data guide](docs/guides/request-data.md), `src/dream/http/` |
| Responses, cookies, static files | [Responses guide](docs/guides/responses.md), `src/dream/http/response.gleam`, `src/dream/controllers/static.gleam` |
| Server start, stop, limits | [Operating guide](docs/guides/operating.md), `src/dream/servers/mist/server.gleam` |
| Streaming | [Streaming guide](docs/guides/streaming.md), [streaming API](docs/reference/streaming-api.md) |
| SSE, WebSockets, broadcaster | [SSE guide](docs/guides/sse.md), [WebSockets guide](docs/guides/websockets.md), `src/dream/servers/mist/`, `src/dream/services/broadcaster.gleam` |
| HTTPS, HTTP/2 | [HTTP/2 guide](docs/guides/http2.md), [Dream vs Mist](docs/reference/dream-vs-mist.md) |
| Tests | [contributing/testing.md](docs/contributing/testing.md), [guides/testing.md](docs/guides/testing.md), `test/dream_test.gleam` |
| A doc, a guide, a code block | [contributing.md](docs/contributing/contributing.md) (code blocks), [tone guide](docs/contributing/tone-guide.md), `gleam.toml` (`[tools.dream_snippets]`) |
| Database, models, operations | [Database guide](docs/guides/database-api.md), [architecture.md](docs/reference/architecture.md) |
| Templates, many formats | [Templates guide](docs/guides/templates.md) |
| Deployment | [Deployment guide](docs/guides/deployment.md), `examples/deployment/` |
| A breaking change | [Upgrade guide](docs/guides/upgrading-to-3.md), `CHANGELOG.md` |
| Release or version | [publishing.md](docs/contributing/publishing.md). Ask a maintainer first |
| An example app | `examples/<name>/README.md` and its tests |

<!-- dream_quality:agents:start dream -->

Follow these rules in each change to the package `dream`. `gleam run -m our_standards` checks the first list.

- `Exceptions.NoReason`: A nolint comment gives its reason after --.
- `Exceptions.UnknownRule`: A nolint comment names a rule of the run.
- `Exceptions.Repeated`: A nolint comment does not repeat another for the same rule and line.
- `Exceptions.Unused`: A nolint comment covers a problem of its rule.
- `Lint.BannedCalls`: The code calls no function on the list. `calls` is `persistent_term:put; erlang:put; application:set_env`. Only in `src/**`.
- `Types.NoPairedOptions`: No two Option fields of a private or opaque type are both set or both empty at each place that builds it.
- `Lint.NoNestedCase`: Cases are nested at most `max_depth` levels deep. `max_depth` is `1`.
- `Lint.NoAnonymousLogic`: The body of an anonymous function is one call. Only in `src/**`.
- `Lint.NoKeptCapture`: A capture goes straight to a function. Only in `src/**`.
- `Functions.FewPaths`: A function has at most `max_paths` paths, unless its whole body is one case with no branch in its subject, and each branch is one expression with no case and no block. `max_paths` is `2`.
- `Api.NoFunctionResult`: A public function returns a value, not a function.
- `Lint.NoHiddenUnusedParameter`: A private function that the module only calls has no _ parameter.
- `Lint.NoPanic`: The code has no panic. Only in `src/**`.
- `Lint.NoLetAssert`: The code has no let assert. Only in `src/**`.
- `Lint.NoAssert`: The code has no assert. Only in `src/**`.
- `Lint.NoTodo`: The code has no todo. Only in `src/**`.
- `Lint.NoEcho`: The code has no echo. Only in `src/**`.
- `Naming.NoGetFromStorage`: A get_ function reads no storage. `storage` is `simplifile`.
- `Functions.BoolPrefix`: A function whose name starts with a listed prefix returns a written Bool. `prefixes` is `is_; has_`.
- `Naming.ListedVerb`: Each function starts with a listed verb, or is named as its value. `named_types` is `Rule`.
  - `verbs`:
    - `create_*`
    - `build_*`
    - `get_*`
    - `walk_*`
    - `find_*`
    - `count_*`
    - `compare_*`
    - `set_*`
    - `add_*`
    - `remove_*`
    - `omit_*`
    - `trim_*`
    - `sort_*`
    - `apply_*`
    - `split_*`
    - `join_*`
    - `parse_*`
    - `format_*`
    - `serialize_*`
    - `deserialize_*`
    - `is_*`
    - `has_*`
    - `validate_*`
    - `require_*`
    - `match_*`
    - `route_*`
    - `handle_*`
    - `recover_from_*`
    - `authenticate_*`
    - `authorize_*`
    - `start_*`
    - `run_*`
    - `stop_*`
    - `shutdown_*`
    - `init_*`
    - `load_*`
    - `save_*`
    - `print_*`
    - `store_*`
    - `restore_*`
    - `delete_*`
    - `copy_*`
    - `*_to_*`
- `Naming.NoModulePrefix`: A public function name does not start with the module name.
- `Naming.NoPropertyWithoutGet`: A function that reads a field starts with get_.
- `Naming.BannedWords`: No name has a banned word. `words` is `ctx; req; res; cfg; msg; val; db; conn; args; err; idx; acc`.
- `Naming.BannedFirstWords`: No function name starts with a banned word. `words` is `do; manage`.
- `Imports.NoNeedlessQualification`: A name is qualified only when it clashes.
- `Modules.NoModuleAndFolder`: No name is both a public module and a public folder.
- `Modules.InternalFolders`: A hidden module is in the folder of its job.
- `Modules.HiddenOutsideInternal`: Only the modules under <package>/internal/ are hidden.
- `Api.NoInternalAttribute`: @internal is only for an item that must stay in the module of an opaque type. `allow` is `opaque`. `callers` is `own`.
- `Modules.PartOrder`: The parts of a file are in the order of `order`. `order` is `imports; types; public_functions; private_functions`.
- `Lint.NoErrorDiscard`: A case directly on a call names the reason of each Error.
- `Lint.NoDroppedError`: No function of gleam/result or gleam/option drops an error of a known type that a call to a public function of the package gives.
- `Api.NoTextError`: A public Result has an error type, not String.
- `Api.NoNilError`: A public Result has an error type, not Nil.
- `Api.SharedError`: Each error type of a package reaches the shared error type. `shared_type` is `dream_errors.Error`.
  - `packages`:
    - `dream_errors`
    - `dream_quality`
    - `dream_test`
    - `dream_snippets`
    - `dream_http_client`
    - `dream_socket_server`
    - `dream_ets`
    - `dream_json`
    - `dream_uuid`
    - `dream_config`
    - `dream_http_server`
    - `dream_opensearch`
    - `dream_postgres`
    - `dream_standards`
    - `dream_quality_matchers`
    - `dream`
    - `dream_mock_server`
    - `dream_model`
    - `dream_migrate`
- `Lint.NoInspectedError`: No error of a known type that a call to a public function of the package gives becomes text through string.inspect.
- `Api.NoHiddenType`: A public signature names only types that a user can import.
- `Functions.ClientPlace`: A client is the first parameter, or the last one without a label. `types` is `Connection; Client; Server`. `place` is `last`.
- `Functions.NoFixedOption`: No Option parameter gets the same kind of value from each call.
- `Functions.NoFixedText`: No parameter that only picks a branch of a case gets a fixed text from each call.
- `Imports.ForbiddenImports`: The files import no forbidden module. `modules` is `*/internal; */internal/**`. Only in `test/**`.
- `Tests.NoHiddenCode`: A test uses only the public API. Only in `test/**`.
- `Tests.NoLostAssertion`: No test throws the result of an assertion away. `assertions` is `dream_test/matchers.or_fail_with`.
- `Tests.NoComparedBool`: No matcher of Bool gets a comparison. `matchers` is `dream_test/matchers.be_true; dream_test/matchers.be_false`. `steps` is `dream_test/matchers.should`.
- `Tests.OneMatcherPerFile`: A file has one matcher. `type_name` is `dream_test/types.MatchResult`. Only in `test/**`.
- `Tests.TestFileForModule`: Each public module with a public function has a test file.
- `Tests.ArrangeActAssert`: Each test has a comment line for each of its sections, in order. `functions` is `dream_test/unit.it; dream_test/unit.skip; dream_test/unit_context.it; dream_test/unit_context.skip`. `sections` is `Arrange; Act; Assert`. `optional_sections` is `Arrange`.
- `Docs.ModuleDoc`: Each module in src has a //// comment.
- `Docs.FunctionDoc`: Each public function in src has a doc comment.
- `Docs.TypeDoc`: Each public type in src has a doc comment.
- `Docs.ConstructorDoc`: Each constructor of a public type in src has a doc comment.
- `Docs.ConstantDoc`: Each public constant in src has a doc comment.
- `Docs.FunctionExample`: The doc comment of each public function in src has a Gleam example.
- `Docs.ReadmeMissingSection`: The README has each section of the list. `sections` is `What is *?; Features; A Quick Example; Installation; Guides; Requirements; About Dream; Contributing; License`.
- `Docs.ReadmeExtraSection`: The README has no section that is not on the list. `sections` is `What is *?; Features; A Quick Example; Installation; Guides; Requirements; About Dream; Contributing; License`.
- `Docs.ReadmeSectionOrder`: The sections of the README are in the order of the list. `sections` is `What is *?; Features; A Quick Example; Installation; Guides; Requirements; About Dream; Contributing; License`.
- `Docs.FenceLanguage`: Each code fence names its language.
- `Docs.GuideContents`: Each guide links to its own headings.
- `Erlang.NoAnonymousFun`: Erlang code passes named functions, not anonymous ones.
- `Git.CommitTitle`: The title of a commit is type(scope): text. `types` is `feat; fix; docs; refactor; test; perf; build; ci; chore`. `type_case` is `exact`. `scope` is `needed`. `scopes` is empty. `scope_patterns` is empty. `breaking_mark` is `allowed`. `first_letter` is `any`.
  - The title names the main subject of the commit. The scope is the issue number, such as DRM-123, or the part of the project when there is no issue. Add ! before the colon for a breaking change.
- `Git.CommitSections`: The text of a commit has each heading of the list. `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer`. `free_types` is empty. `free_type_case` is `exact`.
  - Run git config commit.cleanup scissors, so that Git keeps the ## headings.
  - `## Why This Change Was Made`: The reason for the change. The diff already shows what changed.
  - `## What Was Changed`: Each change, one per line.
  - `## Note to Future Engineer`: The fact that the next engineer needs. Humor goes here, after the fact, and never about a person, a project or a tool.
- `Git.CommitSectionOrder`: The headings of a commit come in the order of the template. `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer`. `free_types` is empty. `free_type_case` is `exact`.
- `Git.EmptyCommitSection`: Each section of a commit holds text. `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer`. `free_types` is empty. `free_type_case` is `exact`.
- `Git.TextBeforeSections`: The body of a commit starts with a heading of the template. `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer`. `free_types` is empty. `free_type_case` is `exact`.
- `Git.BlankLineAfterTitle`: An empty line stands between the title and the body.
- `Git.BranchPrefix`: A branch name starts with a prefix of the list. `prefixes` is `feature/; fix/; release/`. `base` is `main`.
- `Git.PullRequestLabel`: A pull request has a label.
- `Files.NecessaryFiles`: The package has each file of the list.
  - `paths`:
    - `README.md`
    - `LICENSE`
    - `CHANGELOG.md`
    - `CONTRIBUTING.md`
    - `CODE_OF_CONDUCT.md`
    - `SECURITY.md`
    - `docs/guides/`
    - `releases/release-*.md`
    - `Makefile`
    - `.github/workflows/`
    - `.gitignore`
- `Git.ForbiddenFiles`: No secret file is in Git. `patterns` is `**/.env; **/.env.*; **/*.pem; **/*.key; **/*.p12`. `allowed` is `**/.env.example; test/**/*.pem; test/**/*.key; test/**/*.p12`. `path_case` is `any`.
- `Git.ForbiddenFilesIgnored`: Git ignores secret files. `patterns` is `**/.env; **/.env.*; **/*.pem; **/*.key; **/*.p12`. `allowed` is `**/.env.example; test/**/*.pem; test/**/*.key; test/**/*.p12`. `path_case` is `any`.
- `Docs.ReleaseNoteMissingSection`: Each release note has each section of the list. `sections` is `Key Highlights; What's New; Testing; Upgrading; Documentation; Community`.
- `Imports.NoGitDependency`: Only a release branch can use a Git dependency, pinned to a full commit ID.
- `Imports.NoPathDependency`: A package on Hex has no dependency with a path.
- `Imports.DependencyLevels`: Each package under `[dependencies]` is at a lower level than the package.
  - `levels`, in order:
    1. `dream_errors`
    2. `dream_quality, dream_test, dream_snippets, dream_http_client, dream_socket_server, dream_ets, dream_json, dream_uuid, dream_config`
    3. `dream_http_server, dream_opensearch, dream_postgres, dream_standards, dream_quality_matchers`
    4. `dream, dream_mock_server, dream_model, dream_migrate`
- `Imports.ForbiddenDevelopmentDependencies`: No development dependency of a package is one that `forbidden` forbids for it.
  - `forbidden`:
    - `dream_errors: dream_test, dream_quality, dream_standards, dream_snippets`
    - `dream_test: dream_quality, dream_standards, dream_snippets`
    - `dream_snippets: dream_quality, dream_standards`
    - `dream_quality: dream_standards`
    - `dream_quality_matchers: dream_standards`

No tool checks these rules. Do each check before you commit.
- `Functions.LookForExisting`: A new function does a job that no function of the package does yet.
  1. For each function that the change adds, say in one sentence what it does.
  2. Search the package for a function that already does that job, also under another name.
  3. Where two functions have the same body, ask whether they state one fact or two, such as two defaults that are both 10.
  - Good: Each new function does a job that no other function does, and two bodies that are the same state two different facts.
  - If not: Call the function that exists, and delete the new one.
- `Functions.ClosureException`: A closure in src is one of the three exceptions of 3.2.
  1. Find each anonymous function in src that the change adds and whose body uses a name from outside it, such as fn() { send_count(result, limit) }.
  2. Name the exception of 3.2 that it is: the start of a process, a callback that a framework stores, or a library outside Dream that takes only one shape of function, with a comment that says why.
  - Good: Each closure in src is one of the three exceptions, and its body is one call to a named function.
  - If not: Give the value to a named function as a parameter, and pass that function.
- `Git.ReasonInWhy`: The section Why This Change Was Made gives the reason, not the diff again.
  1. Read the section ## Why This Change Was Made of each commit.
  2. For each line, ask whether it says why the change was needed, or only says again what the diff shows.
  - Good: Each line gives a reason that the diff does not show.
  - If not: Write the problem that the change solves, or the need that it meets.
- `Git.TitleNamesSubject`: The title of a commit names its main subject.
  1. Read the title of each commit next to the titles of the commits before it.
  2. Ask whether the title alone tells this commit from each other one.
  3. Read the diff, and ask whether the title is true of it.
  - Good: The title names the main subject, and the diff does what it says.
  - If not: Name the main subject of the change in the title.
- `Git.HumorInNote`: Humor is only in the note, and never about a person, a project or a tool.
  1. Read each section of the message of each commit, and find each joke.
  2. Check that each joke is in ## Note to Future Engineer, after the useful fact.
  3. Check that no joke is about a person, a project or a tool.
  - Good: Each joke is in the note, after the fact, and laughs with the reader.
  - If not: Move the joke into the note, after the fact. Take out a joke about a person, a project or a tool.
- `Errors.NoDroppedReason`: No Error(_) in src drops a reason.
  1. Search the changed files of src for Error(_) and for a case clause that does not name the error.
  2. For each one, ask whether it throws a reason away, also where Lint.NoErrorDiscard does not look: a case on a value, not on a call.
  - Good: Each error keeps its reason, or the code says in its type why there is none.
  - If not: Keep the reason in the error, or map it to a constructor that holds it.
- `Errors.TextAtBoundary`: Errors stay typed, and become text only at a boundary.
  1. Find each place in the change where an error becomes text.
  2. For each one, ask whether it is a system boundary: a log, a response to a client, or a message to a person.
  3. For each public error type, check that it has one constructor for each thing that can go wrong.
  - Good: Each error is a type until a boundary, and only the boundary makes text of it.
  - If not: Return the typed error, and make the text at the boundary.
- `Naming.FullWords`: Names are full words.
  1. Read each name that the change adds: functions, types, constructors, fields, parameters and variables.
  2. For each short form, check that it is one that everyone knows, such as id, http, url or json.
  - Good: Each name is made of full words.
  - If not: Write the word out.
- `Naming.CorrectVerb`: Each function starts with the correct verb.
  1. For each function that the change adds, say in one sentence what it does.
  2. Find its first word in the table of 4.1, and compare the job of that verb with your sentence.
  3. For each function whose name starts with no verb of the table, check the four conditions of "A function named as the value that it gives" in 4.1.
  4. For each function that gives a type on the list `named_types` of `Naming.ListedVerb`, read the name that the value holds, write it in snake case, and compare it with the name of the function: `no_nested_case` makes the rule `NoNestedCase`. If they differ, rename the function to the snake case of the value's name, or give it a verb.
  5. For each function with no verb that has one word, no parameter, or a return type that is an alias or comes from another package, check the four conditions and the two exceptions of 4.1: a builder step, and a factory where only one thing can be meant. If none holds, give the function the verb of its job.
  - Good: The job of each first word is what the function does, and each function with no verb meets the four conditions.
  - If not: Rename the function to the verb whose job it does, everywhere in one change.
- `Naming.PluralNoun`: The noun of a function is plural when it gives more than one item.
  1. For each function that the change adds, read its return type, and say if it gives more than one item.
  2. For each one that gives more than one item, read the last word of its name, and say if that word has a plural.
  - Good: Each function that gives more than one item ends with a plural noun, where the word has a plural: `find_imports` and `load_orders` give a list, `find_import` and `load_order` give one.
  - If not: Rename the function to the plural noun, everywhere in one change.
- `Naming.ValueNameOnlyMakes`: A function named as the value that it gives only makes the value.
  1. List each function that the change adds whose name starts with no verb of the table of 4.1.
  2. Read the body of each one, and list each thing that it does besides make the value: a read of storage, a process that it starts, a change to a state.
  - Good: Each function named as its value only makes the value. Its parameters set the value up. It reads nothing from storage, starts nothing and changes nothing.
  - If not: Give the function the verb of the table of 4.1 whose job it does, everywhere in one change.
- `Naming.PrefixProposal`: Each new prefix has a pull request to Dream.
  1. List each first word of a function that the table of 4.1 does not have.
  2. For each one, find the pull request to Dream that adds it to the naming page.
  - Good: Each new prefix has a pull request to Dream.
  - If not: Open a pull request to Dream that adds the prefix, with its purpose, when to use it, examples and when not to use it.
- `Code.NoWarnings`: Zero warnings.
  1. Run gleam build --warnings-as-errors.
  - Good: The build has no warning.
  - If not: Write the missing code, or remove what is not used. Do not hide a value with _.
- `Code.Formatted`: The code is formatted.
  1. Run gleam format --check src test.
  - Good: The check finds nothing to change.
  - If not: Run gleam format.
- `Api.ArgumentOrder`: The subject is first, then what does the work, then labels.
  1. For each public function that the change adds, find its subject, the value that it acts on.
  2. Check that the subject is first, and the labels last. `Functions.ClientPlace` checks the place of a connection, a client or a server.
  3. Check that a person who acts is by:.
  - Good: Each new function has the same order as the other functions of the package.
  - If not: Put the parameters in the order of 8.1 and 8.2.
- `Api.OptionalFactsInPipe`: Optional facts are pipe steps.
  1. For each public function that the change adds, list its parameters.
  2. For each one, ask whether a caller always needs it.
  - Good: Each optional fact, or fact that can repeat, is a pipe step, and only needed facts are arguments.
  - If not: Make the optional fact a pipe step that sets it.
- `Api.EachFactOnce`: No two arguments of one call can disagree.
  1. For each public function that the change adds, take two of its arguments at a time.
  2. Ask whether one of them already holds the other, such as a person who already has an organization.
  - Good: No call can name a fact two times.
  - If not: Take the argument away, and read the fact from the value that holds it.
- `Api.MistakeDoesNotCompile`: The compiler stops each mistake that it can.
  1. List what a user can get wrong with each public function that the change adds.
  2. For each mistake, ask whether the compiler stops it.
  - Good: The compiler stops each mistake that a type can stop.
  - If not: Make the required fact an argument, or give the unfinished value its own type.
- `Api.PublicHasUse`: Each public name has a user who needs it, and none is public for a test.
  1. For each name that the change makes public, name the user who needs it.
  2. Check that no test is its only caller.
  - Good: Each public name has a user outside the tests.
  - If not: Make the name private, and test it through the public API.
- `Tests.WrittenOut`: Each case is its own it, with one assertion on the value that Act named.
  1. Read each test that the change adds.
  2. Check that Act runs the code one time, that Assert makes one assertion on the value that Act named, and that it compares exact values. Tests.ArrangeActAssert checks the comment lines of the parts.
  - Good: Each it tests one case, with one assertion on the named value.
  - If not: Split the test into one it for each case, and name the value that Act gives.
- `Tests.NameStatesBehavior`: Each test name states the behavior, and stays true if the code or the test is rewritten.
  1. Read the name of each test that the change adds.
  2. Ask whether the name stays true if the code is written another way, or the test checks the same behavior another way.
  - Good: Each name states what the code does for a user.
  - If not: Rename the test to the behavior that it shows.
- `Tests.AssertionIsMatcher`: Each assertion is a matcher.
  1. Read the Assert part of each test that the change adds.
  2. Check that no test computes a Bool or a count and then compares it.
  - Good: Each assertion is a matcher of Dream Test or of test/matchers/.
  - If not: Use the matcher that says what failed, or write one in test/matchers/.
- `Tests.AttackTheCode`: The tests attack the code.
  1. For each function that the change adds or changes, list the inputs that can break it: nothing, the edges, the wrong thing, too much, the wrong order, a broken world and a hostile user.
  2. Find a test for each one that applies.
  - Good: Each kind of input that can break the code has a test.
  - If not: Write the test for each missing kind.
- `Tests.FailsOnOldCode`: For a bug fix, the test fails on the old code.
  1. Run the new test on the code before the fix.
  2. Check that it fails there, and passes with the fix.
  - Good: The test fails on the old code and passes on the new code.
  - If not: Change the test until it fails on the old code.
- `Tests.FullCoverage`: Coverage is 100%.
  1. Run gleam test, and read the coverage line of each file of src.
  - Good: Each file of src has 100% coverage.
  - If not: Test the missing lines through the public API, or delete code that no public call reaches.
- `Docs.TestedBlock`: Each code block has a tested file and a badge.
  1. For each code block that the change adds to a doc, find its file under test/snippets/.
  2. Check the heading with the badge above it, and run gleam run -m dream_snippets.
  - Good: Each block has its file, its badge, and Dream Snippets finds no problem.
  - If not: Put the code in a file under test/snippets/, run it from a test, and add the heading with the badge.
- `Docs.ChangelogEntry`: The changelog has an entry.
  1. Read the entry of the next version in CHANGELOG.md.
  2. Check that it names each change that a user sees.
  - Good: The changelog names each change of this pull request that a user sees.
  - If not: Add the entry under the next version.
- `Docs.SpeakWellOfOthers`: Nothing speaks badly of another project.
  1. Read each text that the change adds: docs, comments, commit messages and the pull request.
  2. Find each place that names another project, tool or person, and read it again.
  - Good: Each such place states the fact and the reason.
  - If not: State the fact and the reason, with no judgment and no joke about them.
- `Git.CorrectLabels`: Each pull request has the correct labels.
  1. Read the labels of the pull request.
  2. Compare them with what the change does.
  - Good: Each label is true of the change.
  - If not: Set the labels that say what the change does.

The pull request has a box for each check of the second list. Tick each box after you do its check.

<!-- dream_quality:agents:end dream -->
