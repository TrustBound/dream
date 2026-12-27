# Standards

<!-- dream_quality:start -->

## Exceptions

### Exceptions.NoReason

A nolint comment gives its reason after --.

**Why?** A reviewer can only check an exception that says why the rule does not hold here.

*A problem fails the check*

### Exceptions.UnknownRule

A nolint comment names a rule of the run.

**Why?** A comment with a misspelled rule name covers nothing, and the problem that it was meant for stays.

*A problem fails the check*

### Exceptions.Repeated

A nolint comment does not repeat another for the same rule and line.

**Why?** Two reasons for one exception leave a reviewer to guess which one is true.

*A problem fails the check*

### Exceptions.Unused

A nolint comment covers a problem of its rule.

**Why?** When the code changes and the problem goes away, a comment that stays would hide the next problem on that line.

*A problem fails the check*

## Lint

### Lint.BannedCalls

The code calls no function on the list.

**Why?** If something happens, a reader can see it in the code. There is no global state, no hidden registration, no configuration that acts by itself.

*A problem fails the check · `calls` is `persistent_term:put; erlang:put; application:set_env` · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#22-explicit-is-better-than-implicit>

### Lint.NoNestedCase

Cases are nested at most `max_depth` levels deep.

**Why?** Nested matches are hard to read and test. A named function says what the step does, and its name shows in a stack trace.

*A problem fails the check · `max_depth` is `1`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#31-never-nest-case>

### Lint.NoAnonymousLogic

The body of an anonymous function is one call.

**Why?** A closure hides what the code depends on. A named function is searchable, and it has a useful name in a stack trace.

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#32-no-closures-or-anonymous-functions-in-src>

### Lint.NoKeptCapture

A capture goes straight to a function.

**Why?** Do not return a capture or keep it in a variable. Then it is a closure: the place that calls it does not show the value that it holds.

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#32-no-closures-or-anonymous-functions-in-src>

### Lint.NoHiddenUnusedParameter

A private function that the module only calls has no _ parameter.

**Why?** Do not hide an unused variable with `_`. Use `_name` only when an interface that you do not control needs the parameter.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#36-no-warnings>

### Lint.NoPanic

The code has no panic.

**Why?** It stops the program of the user. Nobody can handle a crash in a library that they did not write.

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#37-no-panic-let-assert-assert-todo-or-echo-in-src>

### Lint.NoLetAssert

The code has no let assert.

**Why?** It crashes when the value has another shape. Nobody can handle a crash in a library that they did not write.

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#37-no-panic-let-assert-assert-todo-or-echo-in-src>

### Lint.NoAssert

The code has no assert.

**Why?** It crashes when the condition is false. Nobody can handle a crash in a library that they did not write.

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#37-no-panic-let-assert-assert-todo-or-echo-in-src>

### Lint.NoTodo

The code has no todo.

**Why?** It crashes when somebody calls the function. Nobody can handle a crash in a library that they did not write.

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#37-no-panic-let-assert-assert-todo-or-echo-in-src>

### Lint.NoEcho

The code has no echo.

**Why?** It is for debugging. It prints the file and the line into the program of the user, and Gleam refuses to publish it

*A problem fails the check · only in `src/**`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#37-no-panic-let-assert-assert-todo-or-echo-in-src>

### Lint.NoErrorDiscard

A case directly on a call names the reason of each Error.

**Why?** The reason is the only thing that tells a person what went wrong. Without it, a permission problem looks like a missing file.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#61-never-drop-a-reason>

### Lint.NoDroppedError

No function of gleam/result or gleam/option drops an error of a known type that a call to a public function of the package gives.

**Why?** The reason is the only thing that tells a person what went wrong. Without it, a permission problem looks like a missing file.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#61-never-drop-a-reason>

### Lint.NoInspectedError

No error of a known type that a call to a public function of the package gives becomes text through string.inspect.

**Why?** Code can act on a type. It can retry a timeout and not a refused card, and the compiler checks that each case is handled.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#64-an-error-becomes-text-only-at-a-system-boundary>

## Functions

### Functions.LookForExisting

A new function does a job that no function of the package does yet.

**Why?** Write the plainest code that does the job. Before you add a function or a concept, look for an existing one that does the job.

**How to check:**

1. For each function that the change adds, say in one sentence what it does.
2. Search the package for a function that already does that job, also under another name.
3. Where two functions have the same body, ask whether they state one fact or two, such as two defaults that are both 10.

**Good:** Each new function does a job that no other function does, and two bodies that are the same state two different facts.

**If not:** Call the function that exists, and delete the new one.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#23-simple-is-better-than-clever>

### Functions.ClosureException

A closure in src is one of the three exceptions of 3.2.

**Why?** A closure hides what the code depends on. In each case, the body is exactly one call to a named function.

**How to check:**

1. Find each anonymous function in src that the change adds and whose body uses a name from outside it, such as fn() { send_count(result, limit) }.
2. Name the exception of 3.2 that it is: the start of a process, a callback that a framework stores, or a library outside Dream that takes only one shape of function, with a comment that says why.

**Good:** Each closure in src is one of the three exceptions, and its body is one call to a named function.

**If not:** Give the value to a named function as a parameter, and pass that function.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#32-no-closures-or-anonymous-functions-in-src>

### Functions.FewPaths

A function has at most `max_paths` paths, unless its whole body is one case with no branch in its subject, and each branch is one expression with no case and no block.

**Why?** A function does one thing. When a function that does work has three paths, move the choice into a function of its own, and call it.

*A problem fails the check · `max_paths` is `2`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#33-one-job-for-each-function>

### Functions.BoolPrefix

A function whose name starts with a listed prefix returns a written Bool.

**Why?** The verb says what happens.

*A problem fails the check · `prefixes` is `is_; has_`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#41-functions-are-verb_noun>

### Functions.ClientPlace

A client is the first parameter, or the last one without a label.

**Why?** A connection, a client or a server is the last plain argument. Labels come after it.

*A problem fails the check · `types` is `Connection; Client; Server` · `place` is `last`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#82-then-what-does-the-work-then-labels>

### Functions.NoFixedOption

No Option parameter gets the same kind of value from each call.

**Why?** A fact that is always needed is an argument of the constructor. A fact that is optional or can repeat is a pipe step.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#83-build-with-a-pipe-end-with-one-call>

### Functions.NoFixedText

No parameter that only picks a branch of a case gets a fixed text from each call.

**Why?** A wrong name does not compile. A handler for a different message does not compile either.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#88-pass-values-not-names-in-text>

## Types

### Types.NoPairedOptions

No two Option fields of a private or opaque type are both set or both empty at each place that builds it.

**Why?** Choose types that cannot hold a wrong value. That is better than a check that finds the wrong value later.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#24-make-the-wrong-state-impossible>

## Api

### Api.NoFunctionResult

A public function returns a value, not a function.

**Why?** A function takes plain arguments and returns a value. It does not return a function for the caller to chain.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#35-return-values-not-functions>

### Api.NoInternalAttribute

@internal is only for an item that must stay in the module of an opaque type.

**Why?** `@internal` is only for a function or a constant that must stay in the module of an opaque type: only that module can build or read the type, and another module of the package needs it. No package calls the `@internal` code of another package.

*A problem fails the check · `allow` is `opaque` · `callers` is `own`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#54-hidden-code-goes-under-internal>

### Api.NoTextError

A public Result has an error type, not String.

**Why?** A public function returns `Result(value, SomeError)`. The error type has one constructor for each thing that can go wrong.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#62-typed-errors-only>

### Api.NoNilError

A public Result has an error type, not Nil.

**Why?** Do not use `String` or `Nil` as a public error. The error type has one constructor for each thing that can go wrong.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#62-typed-errors-only>

### Api.SharedError

Each error type of a package reaches the shared error type.

**Why?** Every Dream package that can fail maps its own error to `dream_errors.Error(cause)`. An app then matches on one type for every package.

*A problem fails the check · `shared_type` is `dream_errors.Error` · `packages` is `dream_errors; dream_quality; dream_test; dream_snippets; dream_http_client; dream_socket_server; dream_ets; dream_json; dream_uuid; dream_config; dream_http_server; dream_opensearch; dream_postgres; dream_standards; dream_quality_matchers; dream; dream_mock_server; dream_model; dream_migrate`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#63-packages-share-one-error-type>

### Api.NoHiddenType

A public signature names only types that a user can import.

**Why?** If a public function shows a type from `internal/`, the docs print `@internal` and a name that users cannot import. Declare a public type in its public module.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#74-a-public-signature-names-only-public-types>

### Api.ArgumentOrder

The subject is first, then what does the work, then labels.

**Why?** A connection, a client or a server is the last plain argument. Labels come after it.

**How to check:**

1. For each public function that the change adds, find its subject, the value that it acts on.
2. Check that the subject is first, and the labels last. `Functions.ClientPlace` checks the place of a connection, a client or a server.
3. Check that a person who acts is by:.

**Good:** Each new function has the same order as the other functions of the package.

**If not:** Put the parameters in the order of 8.1 and 8.2.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#82-then-what-does-the-work-then-labels>

### Api.OptionalFactsInPipe

Optional facts are pipe steps.

**Why?** A fact that is always needed is an argument of the constructor. A fact that is optional or can repeat is a pipe step.

**How to check:**

1. For each public function that the change adds, list its parameters.
2. For each one, ask whether a caller always needs it.

**Good:** Each optional fact, or fact that can repeat, is a pipe step, and only needed facts are arguments.

**If not:** Make the optional fact a pipe step that sets it.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#83-build-with-a-pipe-end-with-one-call>

### Api.EachFactOnce

No two arguments of one call can disagree.

**Why?** Say each fact once. The person already has an organization, so this call can name a wrong one.

**How to check:**

1. For each public function that the change adds, take two of its arguments at a time.
2. Ask whether one of them already holds the other, such as a person who already has an organization.

**Good:** No call can name a fact two times.

**If not:** Take the argument away, and read the fact from the value that holds it.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#84-say-each-fact-once>

### Api.MistakeDoesNotCompile

The compiler stops each mistake that it can.

**Why?** A required fact is an argument. If a pipe step sets a required fact, the unfinished value has its own type.

**How to check:**

1. List what a user can get wrong with each public function that the change adds.
2. For each mistake, ask whether the compiler stops it.

**Good:** The compiler stops each mistake that a type can stop.

**If not:** Make the required fact an argument, or give the unfinished value its own type.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#87-a-mistake-does-not-compile>

### Api.PublicHasUse

Each public name has a user who needs it, and none is public for a test.

**Why?** You cannot take back a public name without breaking users. A public function for a test is also a shortcut around black-box testing.

**How to check:**

1. For each name that the change makes public, name the user who needs it.
2. Check that no test is its only caller.

**Good:** Each public name has a user outside the tests.

**If not:** Make the name private, and test it through the public API.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#75-nothing-is-public-without-a-use-and-a-test-is-not-a-use>

## Naming

### Naming.NoGetFromStorage

A get_ function reads no storage.

**Why?** The verb says what happens. The noun says what it happens to.

*A problem fails the check · `storage` is `simplifile`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#41-functions-are-verb_noun>

### Naming.ListedVerb

Each function starts with a listed verb, or is named as its value.

**Why?** The verb says what happens. The noun says what it happens to.

*A problem fails the check · `verbs` is `create_*; build_*; get_*; walk_*; find_*; count_*; compare_*; set_*; add_*; remove_*; omit_*; trim_*; sort_*; apply_*; split_*; join_*; parse_*; format_*; serialize_*; deserialize_*; is_*; has_*; validate_*; require_*; match_*; route_*; handle_*; recover_from_*; authenticate_*; authorize_*; start_*; run_*; stop_*; shutdown_*; init_*; load_*; save_*; print_*; store_*; restore_*; delete_*; copy_*; *_to_*` · `named_types` is `Rule`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#41-functions-are-verb_noun>

### Naming.NoModulePrefix

A public function name does not start with the module name.

**Why?** The module already gives the context.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#42-do-not-repeat-the-module-name>

### Naming.NoPropertyWithoutGet

A function that reads a field starts with get_.

**Why?** One rule covers every function. The name also says what it reads when it is imported unqualified.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#42-do-not-repeat-the-module-name>

### Naming.BannedWords

No name has a banned word.

**Why?** Do not shorten a name.

*A problem fails the check · `words` is `ctx; req; res; cfg; msg; val; db; conn; args; err; idx; acc`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#43-full-words>

### Naming.BannedFirstWords

No function name starts with a banned word.

**Why?** Words such as `process_`, `do_` and `manage_` say nothing, so they are not allowed.

*A problem fails the check · `words` is `do; manage`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#48-when-no-prefix-fits>

### Naming.FullWords

Names are full words.

**Why?** Do not shorten a name. The allowed short forms are the ones that everyone knows, such as `id`, `http`, `url`, `html`, `json`, `xml`, `sql` and `api`.

**How to check:**

1. Read each name that the change adds: functions, types, constructors, fields, parameters and variables.
2. For each short form, check that it is one that everyone knows, such as id, http, url or json.

**Good:** Each name is made of full words.

**If not:** Write the word out.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#43-full-words>

### Naming.CorrectVerb

Each function starts with the correct verb.

**Why?** The verb says what happens. The noun says what it happens to.

**How to check:**

1. For each function that the change adds, say in one sentence what it does.
2. Find its first word in the table of 4.1, and compare the job of that verb with your sentence.
3. For each function whose name starts with no verb of the table, check the four conditions of "A function named as the value that it gives" in 4.1.
4. For each function that gives a type on the list `named_types` of `Naming.ListedVerb`, read the name that the value holds, write it in snake case, and compare it with the name of the function: `no_nested_case` makes the rule `NoNestedCase`. If they differ, rename the function to the snake case of the value's name, or give it a verb.
5. For each function with no verb that has one word, no parameter, or a return type that is an alias or comes from another package, check the four conditions and the two exceptions of 4.1: a builder step, and a factory where only one thing can be meant. If none holds, give the function the verb of its job.

**Good:** The job of each first word is what the function does, and each function with no verb meets the four conditions.

**If not:** Rename the function to the verb whose job it does, everywhere in one change.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#41-functions-are-verb_noun>

### Naming.PluralNoun

The noun of a function is plural when it gives more than one item.

**Why?** A verb says nothing about how many items come back. The plural is for the reader of the call.

**How to check:**

1. For each function that the change adds, read its return type, and say if it gives more than one item.
2. For each one that gives more than one item, read the last word of its name, and say if that word has a plural.

**Good:** Each function that gives more than one item ends with a plural noun, where the word has a plural: `find_imports` and `load_orders` give a list, `find_import` and `load_order` give one.

**If not:** Rename the function to the plural noun, everywhere in one change.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#41-functions-are-verb_noun>

### Naming.ValueNameOnlyMakes

A function named as the value that it gives only makes the value.

**Why?** Such a function is a named value. A function that does work, can fail, or gives a different kind of thing keeps its verb.

**How to check:**

1. List each function that the change adds whose name starts with no verb of the table of 4.1.
2. Read the body of each one, and list each thing that it does besides make the value: a read of storage, a process that it starts, a change to a state.

**Good:** Each function named as its value only makes the value. Its parameters set the value up. It reads nothing from storage, starts nothing and changes nothing.

**If not:** Give the function the verb of the table of 4.1 whose job it does, everywhere in one change.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#41-functions-are-verb_noun>

### Naming.PrefixProposal

Each new prefix has a pull request to Dream.

**Why?** A forced prefix tells the reader something false. A private verb in each package gives the same job many names.

**How to check:**

1. List each first word of a function that the table of 4.1 does not have.
2. For each one, find the pull request to Dream that adds it to the naming page.

**Good:** Each new prefix has a pull request to Dream.

**If not:** Open a pull request to Dream that adds the prefix, with its purpose, when to use it, examples and when not to use it.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#48-when-no-prefix-fits>

## Imports

### Imports.NoNeedlessQualification

A name is qualified only when it clashes.

**Why?** Dream code reads as a pipe of plain words. A prefix on each step is noise.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#51-import-names-unqualified>

### Imports.ForbiddenImports

The files import no forbidden module.

**Why?** Tests call the public API, the way that a user does. They do not test private functions, and they do not call modules under `internal/`.

*A problem fails the check · `modules` is `*/internal; */internal/**` · only in `test/**`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#91-test-as-a-user>

### Imports.NoGitDependency

Only a release branch can use a Git dependency, pinned to a full commit ID.

**Why?** A published package depends only on Hex packages. It has no path or Git dependency, also not for development.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#125-releases>

### Imports.NoPathDependency

A package on Hex has no dependency with a path.

**Why?** A published package depends only on Hex packages. It has no path or Git dependency, also not for development.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#125-releases>

### Imports.DependencyLevels

Each package under `[dependencies]` is at a lower level than the package.

**Why?** What a package ships with is at a lower level. If two packages need each other there, the levels are wrong.

*A problem fails the check · `levels` is `dream_errors; dream_quality, dream_test, dream_snippets, dream_http_client, dream_socket_server, dream_ets, dream_json, dream_uuid, dream_config; dream_http_server, dream_opensearch, dream_postgres, dream_standards, dream_quality_matchers; dream, dream_mock_server, dream_model, dream_migrate`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#126-dependencies-point-down>

### Imports.ForbiddenDevelopmentDependencies

No development dependency of a package is one that `forbidden` forbids for it.

**Why?** Without the project of its own, Dream Errors, Dream Test and the tools wait for each other at each new major version of Dream Errors. Then nobody can release first.

*A problem fails the check · `forbidden` is `dream_errors: dream_test, dream_quality, dream_standards, dream_snippets; dream_test: dream_quality, dream_standards, dream_snippets; dream_snippets: dream_quality, dream_standards; dream_quality: dream_standards; dream_quality_matchers: dream_standards`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#126-dependencies-point-down>

## Modules

### Modules.NoModuleAndFolder

No name is both a public module and a public folder.

**Why?** A name is never both a public module and a public folder.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#53-split-by-responsibility-never-by-length>

### Modules.InternalFolders

A hidden module is in the folder of its job.

**Why?** In `internal/`, each module is in the folder of its job.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#54-hidden-code-goes-under-internal>

### Modules.HiddenOutsideInternal

Only the modules under <package>/internal/ are hidden.

**Why?** Gleam has only `pub`. By default, Gleam treats `src/<package>/internal/` as hidden, so `gleam.toml` needs no `internal_modules` line.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#54-hidden-code-goes-under-internal>

### Modules.PartOrder

The parts of a file are in the order of `order`.

*A problem fails the check · `order` is `imports; types; public_functions; private_functions`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#55-order-in-a-file>

## Tests

### Tests.NoHiddenCode

A test uses only the public API.

**Why?** A test does not use an `@internal` item, and does not call a hidden module or an Erlang file under `internal/` with `@external`.

*A problem fails the check · only in `test/**`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#91-test-as-a-user>

### Tests.NoLostAssertion

No test throws the result of an assertion away.

**Why?** `// Assert` makes one assertion on that name and compares exact values.

*A problem fails the check · `assertions` is `dream_test/matchers.or_fail_with`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#92-each-test-is-written-out>

### Tests.NoComparedBool

No matcher of Bool gets a comparison.

**Why?** Do not compute a `Bool` or a count and then compare it.

*A problem fails the check · `matchers` is `dream_test/matchers.be_true; dream_test/matchers.be_false` · `steps` is `dream_test/matchers.should`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#94-every-assertion-is-a-matcher>

### Tests.OneMatcherPerFile

A file has one matcher.

**Why?** Put it in `test/matchers/`, one for each file, made so that other tests can use it.

*A problem fails the check · `type_name` is `dream_test/types.MatchResult` · only in `test/**`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#95-a-custom-matcher-has-its-own-file>

### Tests.TestFileForModule

Each public module with a public function has a test file.

**Why?** Tests call the public API, the way that a user does.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#96-where-test-code-goes>

### Tests.ArrangeActAssert

Each test has a comment line for each of its sections, in order.

**Why?** Act and Assert are never in one pipe. A reader sees where the value came from and what is tested, without the two mixed together.

*A problem fails the check · `functions` is `dream_test/unit.it; dream_test/unit.skip; dream_test/unit_context.it; dream_test/unit_context.skip` · `sections` is `Arrange; Act; Assert` · `optional_sections` is `Arrange`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#92-each-test-is-written-out>

### Tests.WrittenOut

Each case is its own it, with one assertion on the value that Act named.

**Why?** `// Assert` makes one assertion on that name and compares exact values.

**How to check:**

1. Read each test that the change adds.
2. Check that Act runs the code one time, that Assert makes one assertion on the value that Act named, and that it compares exact values. Tests.ArrangeActAssert checks the comment lines of the parts.

**Good:** Each it tests one case, with one assertion on the named value.

**If not:** Split the test into one it for each case, and name the value that Act gives.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#92-each-test-is-written-out>

### Tests.NameStatesBehavior

Each test name states the behavior, and stays true if the code or the test is rewritten.

**Why?** The name is then independent of the implementation. You can rewrite the code, or test the same behavior in a different way, and the name is still true.

**How to check:**

1. Read the name of each test that the change adds.
2. Ask whether the name stays true if the code is written another way, or the test checks the same behavior another way.

**Good:** Each name states what the code does for a user.

**If not:** Rename the test to the behavior that it shows.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#93-a-test-name-states-the-behavior-not-how-it-is-tested>

### Tests.AssertionIsMatcher

Each assertion is a matcher.

**Why?** Do not compute a `Bool` or a count and then compare it.

**How to check:**

1. Read the Assert part of each test that the change adds.
2. Check that no test computes a Bool or a count and then compares it.

**Good:** Each assertion is a matcher of Dream Test or of test/matchers/.

**If not:** Use the matcher that says what failed, or write one in test/matchers/.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#94-every-assertion-is-a-matcher>

### Tests.AttackTheCode

The tests attack the code.

**Why?** A person who wants to show that code works picks input that works. The bugs are in the input that nobody tried.

**How to check:**

1. For each function that the change adds or changes, list the inputs that can break it: nothing, the edges, the wrong thing, too much, the wrong order, a broken world and a hostile user.
2. Find a test for each one that applies.

**Good:** Each kind of input that can break the code has a test.

**If not:** Write the test for each missing kind.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#97-try-to-make-the-code-fail>

### Tests.FailsOnOldCode

For a bug fix, the test fails on the old code.

**Why?** A bug that you find is a success. Keep its test.

**How to check:**

1. Run the new test on the code before the fix.
2. Check that it fails there, and passes with the fix.

**Good:** The test fails on the old code and passes on the new code.

**If not:** Change the test until it fails on the old code.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#97-try-to-make-the-code-fail>

### Tests.FullCoverage

Coverage is 100%.

**Why?** Hidden code that no public call can reach is dead code. Delete it.

**How to check:**

1. Run gleam test, and read the coverage line of each file of src.

**Good:** Each file of src has 100% coverage.

**If not:** Test the missing lines through the public API, or delete code that no public call reaches.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#91-test-as-a-user>

## Docs

### Docs.ModuleDoc

Each module in src has a //// comment.

**Why?** Each module starts with a `////` doc.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#101-document-every-public-item>

### Docs.FunctionDoc

Each public function in src has a doc comment.

**Why?** A public name is a promise to every user. Each public type, constructor, field, function and constant has a doc comment and a test.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#101-document-every-public-item>

### Docs.TypeDoc

Each public type in src has a doc comment.

**Why?** A public name is a promise to every user. Each public type, constructor, field, function and constant has a doc comment and a test.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#101-document-every-public-item>

### Docs.ConstructorDoc

Each constructor of a public type in src has a doc comment.

**Why?** A public name is a promise to every user. Each public type, constructor, field, function and constant has a doc comment and a test.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#101-document-every-public-item>

### Docs.ConstantDoc

Each public constant in src has a doc comment.

**Why?** A public name is a promise to every user. Each public type, constructor, field, function and constant has a doc comment and a test.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#101-document-every-public-item>

### Docs.FunctionExample

The doc comment of each public function in src has a Gleam example.

**Why?** Then give an example with its imports.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#101-document-every-public-item>

### Docs.ReadmeMissingSection

The README has each section of the list.

**Why?** These sections, in this order, with no others:

*A problem fails the check · `sections` is `What is *?; Features; A Quick Example; Installation; Guides; Requirements; About Dream; Contributing; License`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#102-every-readme-has-the-same-shape>

### Docs.ReadmeExtraSection

The README has no section that is not on the list.

**Why?** These sections, in this order, with no others:

*A problem fails the check · `sections` is `What is *?; Features; A Quick Example; Installation; Guides; Requirements; About Dream; Contributing; License`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#102-every-readme-has-the-same-shape>

### Docs.ReadmeSectionOrder

The sections of the README are in the order of the list.

**Why?** These sections, in this order, with no others:

*A problem fails the check · `sections` is `What is *?; Features; A Quick Example; Installation; Guides; Requirements; About Dream; Contributing; License`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#102-every-readme-has-the-same-shape>

### Docs.FenceLanguage

Each code fence names its language.

**Why?** Every fence names its language.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#103-every-code-block-is-tested>

### Docs.GuideContents

Each guide links to its own headings.

**Why?** A guide takes the reader through one real problem from start to finish. It has a table of contents at the top, working code early, numbered steps, common pitfalls, and where to go next.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#104-guides-solve-a-problem>

### Docs.ReleaseNoteMissingSection

Each release note has each section of the list.

**Why?** Release notes have these sections: Key Highlights, What's New, Removed, Bug Fixes, Known Limits, Testing, Upgrading, Documentation, Community. Leave out Removed, Bug Fixes or Known Limits when there is nothing to say.

*A problem fails the check · `sections` is `Key Highlights; What's New; Testing; Upgrading; Documentation; Community`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#125-releases>

### Docs.TestedBlock

Each code block has a tested file and a badge.

**Why?** A block with no tested source can be wrong, and nobody knows until a reader tries it.

**How to check:**

1. For each code block that the change adds to a doc, find its file under test/snippets/.
2. Check the heading with the badge above it, and run gleam run -m dream_snippets.

**Good:** Each block has its file, its badge, and Dream Snippets finds no problem.

**If not:** Put the code in a file under test/snippets/, run it from a test, and add the heading with the badge.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#103-every-code-block-is-tested>

### Docs.ChangelogEntry

The changelog has an entry.

**Why?** The tag, `gleam.toml`, the changelog and the release notes name the same version.

**How to check:**

1. Read the entry of the next version in CHANGELOG.md.
2. Check that it names each change that a user sees.

**Good:** The changelog names each change of this pull request that a user sees.

**If not:** Add the entry under the next version.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#125-releases>

### Docs.SpeakWellOfOthers

Nothing speaks badly of another project.

**Why?** Never speak badly of another project, tool or person. This includes jokes about them.

**How to check:**

1. Read each text that the change adds: docs, comments, commit messages and the pull request.
2. Find each place that names another project, tool or person, and read it again.

**Good:** Each such place states the fact and the reason.

**If not:** State the fact and the reason, with no judgment and no joke about them.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#105-tone>

## Erlang

### Erlang.NoAnonymousFun

Erlang code passes named functions, not anonymous ones.

**Why?** Use it only when Gleam has no way to do the job. Keep it thin, and put the logic and the types in Gleam.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#11-processes-and-erlang-code>

## Git

### Git.CommitTitle

The title of a commit is type(scope): text.

**Why?** In a long list of titles, a reader can tell this commit from each other one and can find it again.

The title names the main subject of the commit. The scope is the issue number, such as DRM-123, or the part of the project when there is no issue. Add ! before the colon for a breaking change.

*A problem fails the check · `types` is `feat; fix; docs; refactor; test; perf; build; ci; chore` · `type_case` is `exact` · `scope` is `needed` · `scopes` is empty · `scope_patterns` is empty · `breaking_mark` is `allowed` · `first_letter` is `any`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.CommitSections

The text of a commit has each heading of the list.

**Why?** The diff already shows what changed. The message is the only place where the reason stays.

Run git config commit.cleanup scissors, so that Git keeps the ## headings.

- `## Why This Change Was Made`: The reason for the change. The diff already shows what changed.
- `## What Was Changed`: Each change, one per line.
- `## Note to Future Engineer`: The fact that the next engineer needs. Humor goes here, after the fact, and never about a person, a project or a tool.

*A problem fails the check · `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer` · `free_types` is empty · `free_type_case` is `exact`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.CommitSectionOrder

The headings of a commit come in the order of the template.

**Why?** The diff already shows what changed. The message is the only place where the reason stays.

*A problem fails the check · `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer` · `free_types` is empty · `free_type_case` is `exact`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.EmptyCommitSection

Each section of a commit holds text.

**Why?** The diff already shows what changed. The message is the only place where the reason stays.

*A problem fails the check · `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer` · `free_types` is empty · `free_type_case` is `exact`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.TextBeforeSections

The body of a commit starts with a heading of the template.

**Why?** The diff already shows what changed. The message is the only place where the reason stays.

*A problem fails the check · `headings` is `## Why This Change Was Made; ## What Was Changed; ## Note to Future Engineer` · `free_types` is empty · `free_type_case` is `exact`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.BlankLineAfterTitle

An empty line stands between the title and the body.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.ReasonInWhy

The section Why This Change Was Made gives the reason, not the diff again.

**Why?** The diff already shows what changed. The message is the only place where the reason stays.

**How to check:**

1. Read the section ## Why This Change Was Made of each commit.
2. For each line, ask whether it says why the change was needed, or only says again what the diff shows.

**Good:** Each line gives a reason that the diff does not show.

**If not:** Write the problem that the change solves, or the need that it meets.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.TitleNamesSubject

The title of a commit names its main subject.

**Why?** In a long list of titles, a reader can tell this commit from each other one and can find it again.

**How to check:**

1. Read the title of each commit next to the titles of the commits before it.
2. Ask whether the title alone tells this commit from each other one.
3. Read the diff, and ask whether the title is true of it.

**Good:** The title names the main subject, and the diff does what it says.

**If not:** Name the main subject of the change in the title.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.HumorInNote

Humor is only in the note, and never about a person, a project or a tool.

**Why?** A person who reads that note probably just went through some pain with this code. So laugh with the reader, never at them.

**How to check:**

1. Read each section of the message of each commit, and find each joke.
2. Check that each joke is in ## Note to Future Engineer, after the useful fact.
3. Check that no joke is about a person, a project or a tool.

**Good:** Each joke is in the note, after the fact, and laughs with the reader.

**If not:** Move the joke into the note, after the fact. Take out a joke about a person, a project or a tool.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#121-a-commit-message-says-why>

### Git.BranchPrefix

A branch name starts with a prefix of the list.

**Why?** `main` is the only long-lived branch. Work on `feature/…` or `fix/…`, and open a pull request.

*A problem fails the check · `prefixes` is `feature/; fix/; release/` · `base` is `main`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#123-branches-and-pull-requests>

### Git.PullRequestLabel

A pull request has a label.

**Why?** Give each pull request the correct labels.

*A problem fails the check*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#123-branches-and-pull-requests>

### Git.ForbiddenFiles

No secret file is in Git.

**Why?** A file that holds a secret is never in Git. An example file with no real value in it, such as `.env.example`, is allowed.

*A problem fails the check · `patterns` is `**/.env; **/.env.*; **/*.pem; **/*.key; **/*.p12` · `allowed` is `**/.env.example; test/**/*.pem; test/**/*.key; test/**/*.p12` · `path_case` is `any`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#124-the-files-that-every-package-has>

### Git.ForbiddenFilesIgnored

Git ignores secret files.

**Why?** A file that holds a secret is never in Git. An example file with no real value in it, such as `.env.example`, is allowed.

*A problem fails the check · `patterns` is `**/.env; **/.env.*; **/*.pem; **/*.key; **/*.p12` · `allowed` is `**/.env.example; test/**/*.pem; test/**/*.key; test/**/*.p12` · `path_case` is `any`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#124-the-files-that-every-package-has>

### Git.CorrectLabels

Each pull request has the correct labels.

**Why?** Give each pull request the correct labels.

**How to check:**

1. Read the labels of the pull request.
2. Compare them with what the change does.

**Good:** Each label is true of the change.

**If not:** Set the labels that say what the change does.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#123-branches-and-pull-requests>

## Files

### Files.NecessaryFiles

The package has each file of the list.

**Why?** The files that every package has

*A problem fails the check · `paths` is `README.md; LICENSE; CHANGELOG.md; CONTRIBUTING.md; CODE_OF_CONDUCT.md; SECURITY.md; docs/guides/; releases/release-*.md; Makefile; .github/workflows/; .gitignore`*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#124-the-files-that-every-package-has>

## Errors

### Errors.NoDroppedReason

No Error(_) in src drops a reason.

**Why?** The reason is the only thing that tells a person what went wrong. Without it, a permission problem looks like a missing file.

**How to check:**

1. Search the changed files of src for Error(_) and for a case clause that does not name the error.
2. For each one, ask whether it throws a reason away, also where Lint.NoErrorDiscard does not look: a case on a value, not on a call.

**Good:** Each error keeps its reason, or the code says in its type why there is none.

**If not:** Keep the reason in the error, or map it to a constructor that holds it.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#61-never-drop-a-reason>

### Errors.TextAtBoundary

Errors stay typed, and become text only at a boundary.

**Why?** Code can act on a type. It can retry a timeout and not a refused card, and the compiler checks that each case is handled.

**How to check:**

1. Find each place in the change where an error becomes text.
2. For each one, ask whether it is a system boundary: a log, a response to a client, or a message to a person.
3. For each public error type, check that it has one constructor for each thing that can go wrong.

**Good:** Each error is a type until a boundary, and only the boundary makes text of it.

**If not:** Return the typed error, and make the text at the boundary.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#64-an-error-becomes-text-only-at-a-system-boundary>

## Code

### Code.NoWarnings

Zero warnings.

**Why?** Code compiles with zero warnings. Do not hide an unused variable with `_`.

**How to check:**

1. Run gleam build --warnings-as-errors.

**Good:** The build has no warning.

**If not:** Write the missing code, or remove what is not used. Do not hide a value with _.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#36-no-warnings>

### Code.Formatted

The code is formatted.

**Why?** Run `gleam format`. Do not argue with it.

**How to check:**

1. Run gleam format --check src test.

**Good:** The check finds nothing to change.

**If not:** Run gleam format.

*A reader checks it, with the checklist*

More: <https://github.com/TrustBound/dream_standards/blob/1.0.0/DREAM_ECOSYSTEM_STANDARDS.md#38-format>

## Checklist

### Checklist.MissingBox

The pull request has a box for each item of the checklist.

**Why?** The steps of the checklist reach the author only in the text of the pull request.

*A problem fails the check · `items` is `A new function does a job that no function of the package does yet.; A closure in src is one of the three exceptions of 3.2.; The section Why This Change Was Made gives the reason, not the diff again.; The title of a commit names its main subject.; Humor is only in the note, and never about a person, a project or a tool.; No Error(_) in src drops a reason.; Errors stay typed, and become text only at a boundary.; Names are full words.; Each function starts with the correct verb.; The noun of a function is plural when it gives more than one item.; A function named as the value that it gives only makes the value.; Each new prefix has a pull request to Dream.; Zero warnings.; The code is formatted.; The subject is first, then what does the work, then labels.; Optional facts are pipe steps.; No two arguments of one call can disagree.; The compiler stops each mistake that it can.; Each public name has a user who needs it, and none is public for a test.; Each case is its own it, with one assertion on the value that Act named.; Each test name states the behavior, and stays true if the code or the test is rewritten.; Each assertion is a matcher.; The tests attack the code.; For a bug fix, the test fails on the old code.; Coverage is 100%.; Each code block has a tested file and a badge.; The changelog has an entry.; Nothing speaks badly of another project.; Each pull request has the correct labels.`*

### Checklist.OpenBox

Each box of the checklist in the pull request has a tick.

**Why?** A tick says that the author did the check. An open box is a check that nobody did.

*A problem fails the check · `items` is `A new function does a job that no function of the package does yet.; A closure in src is one of the three exceptions of 3.2.; The section Why This Change Was Made gives the reason, not the diff again.; The title of a commit names its main subject.; Humor is only in the note, and never about a person, a project or a tool.; No Error(_) in src drops a reason.; Errors stay typed, and become text only at a boundary.; Names are full words.; Each function starts with the correct verb.; The noun of a function is plural when it gives more than one item.; A function named as the value that it gives only makes the value.; Each new prefix has a pull request to Dream.; Zero warnings.; The code is formatted.; The subject is first, then what does the work, then labels.; Optional facts are pipe steps.; No two arguments of one call can disagree.; The compiler stops each mistake that it can.; Each public name has a user who needs it, and none is public for a test.; Each case is its own it, with one assertion on the value that Act named.; Each test name states the behavior, and stays true if the code or the test is rewritten.; Each assertion is a matcher.; The tests attack the code.; For a bug fix, the test fails on the old code.; Coverage is 100%.; Each code block has a tested file and a badge.; The changelog has an entry.; Nothing speaks badly of another project.; Each pull request has the correct labels.`*

<!-- dream_quality:end -->
