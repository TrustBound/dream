## Description

<!-- Provide a clear description of what this PR does -->

## Related Issue

<!-- Link to the issue this PR addresses (if applicable) -->
Fixes #(issue number)

## Type of Change

<!-- Mark the relevant option with an "x" -->

- [ ] 🐛 Bug fix (non-breaking change that fixes an issue)
- [ ] ✨ New feature (non-breaking change that adds functionality)
- [ ] 💥 Breaking change (fix or feature that would cause existing functionality to not work as expected)
- [ ] 📝 Documentation update
- [ ] ♻️ Refactoring (no functional changes)
- [ ] 🧪 Test updates
- [ ] 🔧 Build/CI changes

## Changes Made

<!-- List the key changes in this PR -->

- 
- 
- 

## Testing

<!-- Describe how you tested these changes -->

- [ ] Unit tests added/updated
- [ ] Integration tests added/updated
- [ ] All tests pass (`make test`)
- [ ] Code formatted with `gleam format`
- [ ] No compiler warnings

## Documentation

<!-- Check all that apply -->

- [ ] HexDocs updated (if API changes)
- [ ] README updated (if user-facing changes)
- [ ] Guide/tutorial updated (if relevant)
- [ ] Examples updated (if relevant)
- [ ] CHANGELOG updated (for maintainer review)

## Breaking Changes

<!-- If this is a breaking change, describe the impact and migration path -->

N/A

## Checklist

<!-- Mark completed items with an "x" -->

- [ ] I have read the [contributing guidelines](../CONTRIBUTING.md)
- [ ] My code follows Dream's [design principles](../docs/reference/design-principles.md)
- [ ] My code follows Dream's [naming conventions](../docs/reference/naming-conventions.md)
- [ ] I have added tests that prove my fix is effective or that my feature works
- [ ] All new and existing tests pass
- [ ] I have commented my code, particularly in hard-to-understand areas
- [ ] I have made corresponding changes to the documentation

## Screenshots (if applicable)

<!-- Add screenshots to help explain your changes -->

## Additional Context

<!-- Add any other context about the PR here -->


<!-- dream_quality:start -->

## Checklist

**Do not tick a box unless you did the check. If you did not do it, do it now, and then tick it.**

The ticks are true for everything in this pull request until it is merged. If a later change touches an item, do that check again. If this change has nothing for an item, the check is done: tick it.

- [ ] **A new function does a job that no function of the package does yet.**
  <details><summary>How to check</summary>

  1. For each function that the change adds, say in one sentence what it does.
  2. Search the package for a function that already does that job, also under another name.
  3. Where two functions have the same body, ask whether they state one fact or two, such as two defaults that are both 10.

  **Good:** Each new function does a job that no other function does, and two bodies that are the same state two different facts.

  **If not:** Call the function that exists, and delete the new one.

  </details>
- [ ] **A closure in src is one of the three exceptions of 3.2.**
  <details><summary>How to check</summary>

  1. Find each anonymous function in src that the change adds and whose body uses a name from outside it, such as fn() { send_count(result, limit) }.
  2. Name the exception of 3.2 that it is: the start of a process, a callback that a framework stores, or a library outside Dream that takes only one shape of function, with a comment that says why.

  **Good:** Each closure in src is one of the three exceptions, and its body is one call to a named function.

  **If not:** Give the value to a named function as a parameter, and pass that function.

  </details>
- [ ] **The section Why This Change Was Made gives the reason, not the diff again.**
  <details><summary>How to check</summary>

  1. Read the section ## Why This Change Was Made of each commit.
  2. For each line, ask whether it says why the change was needed, or only says again what the diff shows.

  **Good:** Each line gives a reason that the diff does not show.

  **If not:** Write the problem that the change solves, or the need that it meets.

  </details>
- [ ] **The title of a commit names its main subject.**
  <details><summary>How to check</summary>

  1. Read the title of each commit next to the titles of the commits before it.
  2. Ask whether the title alone tells this commit from each other one.
  3. Read the diff, and ask whether the title is true of it.

  **Good:** The title names the main subject, and the diff does what it says.

  **If not:** Name the main subject of the change in the title.

  </details>
- [ ] **Humor is only in the note, and never about a person, a project or a tool.**
  <details><summary>How to check</summary>

  1. Read each section of the message of each commit, and find each joke.
  2. Check that each joke is in ## Note to Future Engineer, after the useful fact.
  3. Check that no joke is about a person, a project or a tool.

  **Good:** Each joke is in the note, after the fact, and laughs with the reader.

  **If not:** Move the joke into the note, after the fact. Take out a joke about a person, a project or a tool.

  </details>
- [ ] **No Error(_) in src drops a reason.**
  <details><summary>How to check</summary>

  1. Search the changed files of src for Error(_) and for a case clause that does not name the error.
  2. For each one, ask whether it throws a reason away, also where Lint.NoErrorDiscard does not look: a case on a value, not on a call.

  **Good:** Each error keeps its reason, or the code says in its type why there is none.

  **If not:** Keep the reason in the error, or map it to a constructor that holds it.

  </details>
- [ ] **Errors stay typed, and become text only at a boundary.**
  <details><summary>How to check</summary>

  1. Find each place in the change where an error becomes text.
  2. For each one, ask whether it is a system boundary: a log, a response to a client, or a message to a person.
  3. For each public error type, check that it has one constructor for each thing that can go wrong.

  **Good:** Each error is a type until a boundary, and only the boundary makes text of it.

  **If not:** Return the typed error, and make the text at the boundary.

  </details>
- [ ] **Names are full words.**
  <details><summary>How to check</summary>

  1. Read each name that the change adds: functions, types, constructors, fields, parameters and variables.
  2. For each short form, check that it is one that everyone knows, such as id, http, url or json.

  **Good:** Each name is made of full words.

  **If not:** Write the word out.

  </details>
- [ ] **Each function starts with the correct verb.**
  <details><summary>How to check</summary>

  1. For each function that the change adds, say in one sentence what it does.
  2. Find its first word in the table of 4.1, and compare the job of that verb with your sentence.
  3. For each function whose name starts with no verb of the table, check the four conditions of "A function named as the value that it gives" in 4.1.
  4. For each function that gives a type on the list `named_types` of `Naming.ListedVerb`, read the name that the value holds, write it in snake case, and compare it with the name of the function: `no_nested_case` makes the rule `NoNestedCase`. If they differ, rename the function to the snake case of the value's name, or give it a verb.
  5. For each function with no verb that has one word, no parameter, or a return type that is an alias or comes from another package, check the four conditions and the two exceptions of 4.1: a builder step, and a factory where only one thing can be meant. If none holds, give the function the verb of its job.

  **Good:** The job of each first word is what the function does, and each function with no verb meets the four conditions.

  **If not:** Rename the function to the verb whose job it does, everywhere in one change.

  </details>
- [ ] **The noun of a function is plural when it gives more than one item.**
  <details><summary>How to check</summary>

  1. For each function that the change adds, read its return type, and say if it gives more than one item.
  2. For each one that gives more than one item, read the last word of its name, and say if that word has a plural.

  **Good:** Each function that gives more than one item ends with a plural noun, where the word has a plural: `find_imports` and `load_orders` give a list, `find_import` and `load_order` give one.

  **If not:** Rename the function to the plural noun, everywhere in one change.

  </details>
- [ ] **A function named as the value that it gives only makes the value.**
  <details><summary>How to check</summary>

  1. List each function that the change adds whose name starts with no verb of the table of 4.1.
  2. Read the body of each one, and list each thing that it does besides make the value: a read of storage, a process that it starts, a change to a state.

  **Good:** Each function named as its value only makes the value. Its parameters set the value up. It reads nothing from storage, starts nothing and changes nothing.

  **If not:** Give the function the verb of the table of 4.1 whose job it does, everywhere in one change.

  </details>
- [ ] **Each new prefix has a pull request to Dream.**
  <details><summary>How to check</summary>

  1. List each first word of a function that the table of 4.1 does not have.
  2. For each one, find the pull request to Dream that adds it to the naming page.

  **Good:** Each new prefix has a pull request to Dream.

  **If not:** Open a pull request to Dream that adds the prefix, with its purpose, when to use it, examples and when not to use it.

  </details>
- [ ] **Zero warnings.**
  <details><summary>How to check</summary>

  1. Run gleam build --warnings-as-errors.

  **Good:** The build has no warning.

  **If not:** Write the missing code, or remove what is not used. Do not hide a value with _.

  </details>
- [ ] **The code is formatted.**
  <details><summary>How to check</summary>

  1. Run gleam format --check src test.

  **Good:** The check finds nothing to change.

  **If not:** Run gleam format.

  </details>
- [ ] **The subject is first, then what does the work, then labels.**
  <details><summary>How to check</summary>

  1. For each public function that the change adds, find its subject, the value that it acts on.
  2. Check that the subject is first, and the labels last. `Functions.ClientPlace` checks the place of a connection, a client or a server.
  3. Check that a person who acts is by:.

  **Good:** Each new function has the same order as the other functions of the package.

  **If not:** Put the parameters in the order of 8.1 and 8.2.

  </details>
- [ ] **Optional facts are pipe steps.**
  <details><summary>How to check</summary>

  1. For each public function that the change adds, list its parameters.
  2. For each one, ask whether a caller always needs it.

  **Good:** Each optional fact, or fact that can repeat, is a pipe step, and only needed facts are arguments.

  **If not:** Make the optional fact a pipe step that sets it.

  </details>
- [ ] **No two arguments of one call can disagree.**
  <details><summary>How to check</summary>

  1. For each public function that the change adds, take two of its arguments at a time.
  2. Ask whether one of them already holds the other, such as a person who already has an organization.

  **Good:** No call can name a fact two times.

  **If not:** Take the argument away, and read the fact from the value that holds it.

  </details>
- [ ] **The compiler stops each mistake that it can.**
  <details><summary>How to check</summary>

  1. List what a user can get wrong with each public function that the change adds.
  2. For each mistake, ask whether the compiler stops it.

  **Good:** The compiler stops each mistake that a type can stop.

  **If not:** Make the required fact an argument, or give the unfinished value its own type.

  </details>
- [ ] **Each public name has a user who needs it, and none is public for a test.**
  <details><summary>How to check</summary>

  1. For each name that the change makes public, name the user who needs it.
  2. Check that no test is its only caller.

  **Good:** Each public name has a user outside the tests.

  **If not:** Make the name private, and test it through the public API.

  </details>
- [ ] **Each case is its own it, with one assertion on the value that Act named.**
  <details><summary>How to check</summary>

  1. Read each test that the change adds.
  2. Check that Act runs the code one time, that Assert makes one assertion on the value that Act named, and that it compares exact values. Tests.ArrangeActAssert checks the comment lines of the parts.

  **Good:** Each it tests one case, with one assertion on the named value.

  **If not:** Split the test into one it for each case, and name the value that Act gives.

  </details>
- [ ] **Each test name states the behavior, and stays true if the code or the test is rewritten.**
  <details><summary>How to check</summary>

  1. Read the name of each test that the change adds.
  2. Ask whether the name stays true if the code is written another way, or the test checks the same behavior another way.

  **Good:** Each name states what the code does for a user.

  **If not:** Rename the test to the behavior that it shows.

  </details>
- [ ] **Each assertion is a matcher.**
  <details><summary>How to check</summary>

  1. Read the Assert part of each test that the change adds.
  2. Check that no test computes a Bool or a count and then compares it.

  **Good:** Each assertion is a matcher of Dream Test or of test/matchers/.

  **If not:** Use the matcher that says what failed, or write one in test/matchers/.

  </details>
- [ ] **The tests attack the code.**
  <details><summary>How to check</summary>

  1. For each function that the change adds or changes, list the inputs that can break it: nothing, the edges, the wrong thing, too much, the wrong order, a broken world and a hostile user.
  2. Find a test for each one that applies.

  **Good:** Each kind of input that can break the code has a test.

  **If not:** Write the test for each missing kind.

  </details>
- [ ] **For a bug fix, the test fails on the old code.**
  <details><summary>How to check</summary>

  1. Run the new test on the code before the fix.
  2. Check that it fails there, and passes with the fix.

  **Good:** The test fails on the old code and passes on the new code.

  **If not:** Change the test until it fails on the old code.

  </details>
- [ ] **Coverage is 100%.**
  <details><summary>How to check</summary>

  1. Run gleam test, and read the coverage line of each file of src.

  **Good:** Each file of src has 100% coverage.

  **If not:** Test the missing lines through the public API, or delete code that no public call reaches.

  </details>
- [ ] **Each code block has a tested file and a badge.**
  <details><summary>How to check</summary>

  1. For each code block that the change adds to a doc, find its file under test/snippets/.
  2. Check the heading with the badge above it, and run gleam run -m dream_snippets.

  **Good:** Each block has its file, its badge, and Dream Snippets finds no problem.

  **If not:** Put the code in a file under test/snippets/, run it from a test, and add the heading with the badge.

  </details>
- [ ] **The changelog has an entry.**
  <details><summary>How to check</summary>

  1. Read the entry of the next version in CHANGELOG.md.
  2. Check that it names each change that a user sees.

  **Good:** The changelog names each change of this pull request that a user sees.

  **If not:** Add the entry under the next version.

  </details>
- [ ] **Nothing speaks badly of another project.**
  <details><summary>How to check</summary>

  1. Read each text that the change adds: docs, comments, commit messages and the pull request.
  2. Find each place that names another project, tool or person, and read it again.

  **Good:** Each such place states the fact and the reason.

  **If not:** State the fact and the reason, with no judgment and no joke about them.

  </details>
- [ ] **Each pull request has the correct labels.**
  <details><summary>How to check</summary>

  1. Read the labels of the pull request.
  2. Compare them with what the change does.

  **Good:** Each label is true of the change.

  **If not:** Set the labels that say what the change does.

  </details>

<!-- dream_quality:end -->
