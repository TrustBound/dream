# API Design

These rules say how every package in the Dream ecosystem shapes the functions and types a user calls. Each rule has a test, so a designer or a reviewer can check a design against it.

## Core Principle

**A user who has learned one Dream package can guess how the next one is called.** The HTTP client, the PostgreSQL client and the test framework do different jobs. They read the same way: a value, one step per line, then the call that finishes it.

Before you design, read how well-known libraries for the same job shape their API, from their current documentation. What they do is evidence to weigh, not a reason to copy them. Then pick the design that is most correct, clearest to read, plainest to use. What a design costs to build is a fact to state. It is never the reason to choose a weaker design.

The [Naming Conventions](naming-conventions.md) say what to call things. The [Public API](public-api.md) rules say what a package makes public. This page says how the public functions and types fit together.

Examples marked as real come from published Dream packages. The others are partial code from an imagined shop app, so one shape is easy to see.

## Rules for a call

### 1. The subject comes first

The value a function acts on is its first argument.

**Test:** can you write the call as `subject |> verb(..)` with no `_`?

#### ❌ Bad: the order is steered into second place <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_subject_bad.gleam#L15"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  order |> save_order(connection)
```

#### ✅ Good: the order is the subject <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_subject_good.gleam#L15"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  order |> save_order(connection)
```

A pipe reads top to bottom, one step per line. A `_` in a pipe means the function's arguments are in the wrong order.

For a collection, such as a table or a cache, the collection is the subject. Gleam's own `dict.get(dict, key)` reads the same way.

### 2. What does the work comes after the subject

Most calls need something long-lived to do their work: a database connection, an HTTP client, a running server. It is never the subject. It is the last plain argument, after the subject and before any labels.

#### ✅ Good: real, from dream_postgres. The query is the subject. The connection comes last <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_worker_query.gleam#L34-L37"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  "SELECT id, email, name FROM users WHERE email = $1"
  |> query
  |> parameter(text, email)
  |> maybe_one(user_row(), connection)
```

When a call is made on behalf of a person, the person is always the label `by:`.

#### ✅ Good: the person is the label `by:` <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_worker_person.gleam#L19"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  invoice |> approve_invoice(billing, by: clerk)
```

**Test:** across the package, is the order always subject, then what does the work, then labels? Is the person always `by:`?

### 3. Build with a pipe, end with one call

Facts that are always needed are arguments of the constructor. Facts that are optional or can repeat are pipe steps. One function ends the pipe and does the work.

#### ✅ Good: real, from dream_http_client <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_pipe_http_client.gleam#L4-L17"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_http_client/client.{
  add_header, host, method, new, path, scheme, send,
}
import gleam/http.{Get, Https}

pub fn load_user(token: String) {
  new()
  |> method(Get)
  |> scheme(Https)
  |> host("api.example.com")
  |> path("/users/123")
  |> add_header("Authorization", "Bearer " <> token)
  |> send()
}
```

#### ✅ Good: real, from dream_test <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_pipe_matchers.gleam#L19-L23"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  "  hello  "
  |> trim()
  |> should
  |> be_equal("hello")
  |> or_fail_with("Should remove surrounding whitespace")
```

**Test:** is any optional fact passed as an argument where a pipe step would do?

Each line states one fact. Adding an option later adds a function, so no existing call changes.

### 4. Say each fact once in a call

No two arguments of one call carry the same fact.

**Test:** can two arguments of this call disagree?

#### ❌ Bad: two arguments carry the organization <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_fact_once_bad.gleam#L19"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  report |> save_report(connection, organization: "acme", by: admin)
```

#### ✅ Good: the person holds the organization <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_fact_once_good.gleam#L19"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  report |> save_report(connection, by: admin)
```

This rule is about one call. Passing the same connection and the same person to three calls in a row is three statements, each complete on its own. It is not repetition.

### 5. Join values only when they live equally long

Two values may become one when they belong together: a person's id with their organization, a query with its parameters. A value that lasts for one call or one request is never joined with a value that lasts for the whole app.

**Test:** does the joined value mix something short-lived with something long-lived?

#### ❌ Bad: the person is hidden inside a value that looks like a service <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_join_bad.gleam#L23-L25"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  let billing_as_clerk = bind_person(billing, clerk)

  approve_invoice(invoice, billing_as_clerk)
```

#### ✅ Good: the person is the label `by:` <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_worker_person.gleam#L19"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  invoice |> approve_invoice(billing, by: clerk)
```

A joined value hides one thing inside the other, so the signature no longer shows what the function needs. Dream's web toolkit draws the same line between `context`, which is per request, and `services`, which are shared.

### 6. One shape for every case

Related features share one interface.

**Test:** write every case side by side. Do they read alike?

#### ❌ Bad: three labels for one idea, in two argument orders <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_one_shape_bad.gleam#L24-L28"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  [
    load_invoice(billing, invoice_id, as_person: clerk),
    approve_invoice(billing, invoice_id, by: clerk),
    create_invoice(request, started_by: clerk),
  ]
```

#### ✅ Good: one shape for every call <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_one_shape_good.gleam#L24-L28"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  [
    load_invoice(invoice_id, billing, by: clerk),
    approve_invoice(invoice_id, billing, by: clerk),
    create_invoice(request, billing, by: clerk),
  ]
```

A new feature that needs its own way of being called is a sign that it is a case of something the package already has.

### 7. Few arguments

Most calls need the subject, what does the work, sometimes the person.

**Test:** more than three arguments after the subject? Look for one of three causes:

- a fact said twice (rule 4)
- an optional fact that belongs in a pipe step (rule 3)
- several arguments that are really one value with no type yet (rule 10)

## Rules for types

### 8. A mistake does not compile

**Test:** list what a user can get wrong with your API. For each item, does the compiler stop it? Write down what is left for a check at start or at run time, with the reason it cannot be a type.

A required fact is an argument, so it cannot be left out. When a required fact is set by a pipe step, the unfinished value gets its own type.

#### ✅ Good: a reminder with no time is a `ReminderDraft`. `add_reminder` does not accept one <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_draft_type.gleam#L20-L37"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn reminder(
  name name: String,
  to topic: Topic(message),
) -> ReminderDraft(message) {
  ReminderDraft(name:, topic:)
}

pub fn daily_at(
  draft: ReminderDraft(message),
  hour hour: Int,
  minute minute: Int,
) -> Reminder(message) {
  Reminder(draft:, hour:, minute:)
}

pub fn add_reminder(config: Config, reminder: Reminder(message)) -> Config {
  Config(reminder_names: [reminder.draft.name, ..config.reminder_names])
}
```

### 9. Pass values, never names as text

A thing is named once, in its own constructor. Everywhere else it is passed as a value.

**Test:** is anything identified by a string that a typo could break?

#### ❌ Bad: the topic is a name as text <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_values_bad.gleam#L7"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
  subscribe(to: "order_paid", handler: send_receipt)
```

#### ✅ Good: the value carries its type, so a handler for the wrong kind of message does not compile <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_values_good.gleam#L13-L19"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn order_paid() -> Topic(OrderPaid) {
  Topic(name: "order_paid")
}

pub fn subscribe_receipts() -> Nil {
  subscribe(to: order_paid(), handler: send_receipt)
}
```

### 10. A value gets its shape before its name

Write the type out, with every case it can hold, before you name it or the function that returns it.

**Test:** can you write the complete type definition right now?

A value with no definition gets a vague name, because nobody yet knows what it is. Once the cases are written down, the name is usually plain.

### 11. A few outcomes are a type with a case for each

When an answer has a small number of outcomes, return a type with one case per outcome.

#### ✅ Good: one case for each outcome <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_outcomes.gleam#L3-L10"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub type Access {
  /// The person may do this to none of them.
  NoAccess(reason: String)
  /// Only to the things the person owns.
  OwnAccess(owner: String)
  /// To everything in the organization.
  FullAccess
}
```

**Test:** if a caller forgets one outcome, does their code compile?

With an opaque value, the "nothing is allowed" outcome can be skipped without anyone noticing. With three cases, a `case` that misses one is a compile error. See [Public API](public-api.md) rule 3 for when constructors are public.

### 12. Everything a function needs is in its signature

Pass named functions. Do not capture values in anonymous ones. A dependency that is captured cannot be seen by the reader or replaced in a test.

## Rules for names

### 13. One prefix, one job

Follow the [Naming Conventions](naming-conventions.md). Read the section for a prefix before you use it.

**Test:** does the standard already give this job to another prefix?

`load_` reads from storage, so a function that reads many rows is `load_orders`, not `list_orders`. `authorize_` checks a permission, so the check is `authorize_action`, not `check_action`. A new verb is fine when no listed prefix has that job.

### 14. A name says what the thing is

**Test:** for each word in the name, ask what exactly it refers to. What is being filtered? What is being listed? If you cannot answer in one sentence, the word is wrong.

A value that describes which records a person may reach does not filter anything. The store that receives it does the filtering. So the value is not a "filter". It is the person's access.

### 15. One meaning per word across the ecosystem

**Test:** search the other Dream packages for the word. Is it already used for something else?

A word a user learned in one package means the same thing in the next. In the web toolkit, `scope` is a group of routes under a guard, and `context` is per-request data. In dream_postgres, a `query` is SQL with its parameters, and a `row` reads columns into a type. A new package uses those words only with those meanings, or picks another word.

## Rules for data

### 16. Time is UTC in code

Every time in a Dream package is UTC. So is every time in the app code that calls it. A time zone exists only in the user interface: the browser or the command line. The interface turns a person's local time into UTC before it sends it. It turns UTC back into local time when it shows it.

**Test:** does any function take a time zone, store one or convert with one?

Comparing, sorting or adding times in mixed zones is where the mistakes happen. With one zone in code, they cannot.

A repeating time, such as a daily schedule, is a UTC time too. Its local display moves by one hour when the user's clocks change.

### 17. The app owns its data

A Dream package does not keep its own copy of what the app already knows. When it needs that data, it asks through a named function the app supplies.

#### ✅ Good: the package asks the app through a named function <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/api_design_app_data.gleam#L30-L42"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn load_organizations(
  connection: Connection,
) -> Result(List(String), Error(ShopError)) {
  load_active_organization_ids(connection)
}

pub fn digest_reminder(connection: Connection) -> Reminder {
  reminder(
    name: "digest",
    to: digest_due(),
    for: every_organization(load_organizations, connection),
  )
}
```

**Test:** does the package store something that can go stale when the app's own data changes?

Every Dream package is a library, not a framework. The app decides where its people, roles or organizations live.

### 18. Identity comes from the person

Who is acting comes from the person passed in `by:`. Which organization they act in comes from that same person.

**Test:** can a caller name an organization, an owner or a role that is not their own?

Identity is never read from a request body or from a separate argument.

## Before You Propose an API

Write every case as the code a user would type, with its import lines. If a reader has to imagine any part of it, it is not ready. Then ask:

1. Can each call be written `subject |> verb(..)` with no `_`?
2. Is the order always subject, then what does the work, then labels, with the person as `by:`?
3. Is any optional fact an argument where a pipe step would do?
4. Can two arguments of one call disagree?
5. Does a joined value mix something short-lived with something long-lived?
6. Written side by side, do all cases read alike?
7. More than three arguments after the subject?
8. What can a user get wrong, and does the compiler stop it?
9. Is anything identified by a string?
10. Can you write each complete type right now?
11. If a caller forgets an outcome, does it compile?
12. Is every dependency in the signature?
13. Does the naming standard already give this job to another prefix?
14. For each word in a name, what exactly does it refer to?
15. Does another Dream package use this word for something else?
16. Does any function take a time zone, store one or convert with one?
17. Does the package store something the app already owns?
18. Can a caller name an identity that is not their own?

When a design has to break a rule, say which one in the pull request, with the reason.
