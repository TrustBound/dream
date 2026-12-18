# Public API

These rules say what Dream and every `dream_*` package make public, and how. A public name is a promise to every user, so we plan it with care.

## Core Principle

**Design the public API for what users will need, not only for what someone asked for.** Work out those needs before you write code. Use these sources:

- The feature itself: what the protocol or the standard lets a user do.
- Other well-known libraries for the same job: what their users reach for.
- Our own apps: what real code does with the package.

Only the way we build things stays hidden.

## Rules

### 1. Each public type comes complete

Users can build the type and read each part of it. When it makes sense, users can also turn it into text. Do not wait for someone to ask for the missing function.

#### ✅ Good: the user can build a `Vector`, read its numbers back and ask for its size <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/public_api_vector.gleam#L10-L15"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn numbers_and_size(
  floats: List(Float),
) -> Result(#(List(Float), Int), VectorError) {
  use embedding <- try(list_to_vector(floats))
  Ok(#(vector_to_list(embedding), get_vector_dimensions(embedding)))
}
```

❌ **Bad:** a type that users can build but cannot read. The first user who needs to read it must open an issue and wait for a release.

### 2. Internals stay hidden

The wire format, process messages, caches and other parts of how the package works are not public. An opaque type protects those internals. It never hides the user's own data from them.

### 3. Constructors are public when users build or match on the type

When users build a value or match on it, the type is a plain public type with its constructors.

#### ✅ Good: users build and match on a range, so its constructors are public <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/public_api_range.gleam#L10-L21"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn from_today(today: Int) -> Range(Int) {
  Range(lower: Inclusive(today), upper: Unbounded)
}

pub fn describe_start(days: Range(Int)) -> String {
  case days {
    EmptyRange -> "empty"
    Range(lower: Unbounded, ..) -> "no start"
    Range(lower: Inclusive(day), ..) -> "from day " <> int.to_string(day)
    Range(lower: Exclusive(day), ..) -> "after day " <> int.to_string(day)
  }
}
```

Otherwise the type is opaque. It then has a function for each thing a user reads from it, as `Vector` has `vector_to_list` and `get_vector_dimensions`.

### 4. Each public name is documented and tested

Each public type, constructor, function and constant has a doc comment. Black-box tests cover it through the public API, the same way a user calls it. Coverage is 100%.

### 5. A public signature names only public types

No public docs page shows a hidden type. When a page shows `@internal`, users see a name they cannot import or read about.

❌ **Bad:** when a public function takes a hidden type, HexDocs prints its signature as `pub fn named_connection(name: process.Name(@internal PoolMessage(config.Settings)), …)`.

### 6. A public type is declared in its public module

Declare each public type in the public module that users import. Do not make it an alias of a type in a hidden module.

Gleam does not re-export a type. The compiler replaces an alias with the type it points to. So the docs print the hidden type, and on the alias line they print it with `@internal`.

#### ❌ Bad: `pool.gleam` makes the public name an alias of a hidden type <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/public_api_alias_bad.gleam#L12-L13"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub type PoolName =
  process.Name(pool_message.PoolMessage(Settings))
```

✅ **Good:** the public module declares the type. Hidden modules work with plain functions and values. The public module puts them together.

When the public module must import a hidden module that also needs the type, the import cycle shows that the layout is wrong. Move the code that needs the type, instead of moving the type.

### 7. Hidden code goes under `internal/`, in the folder of its job

Gleam has only `pub`, so a module that other modules of the package use is `pub` too. Gleam treats every module under `<package>/internal/` as internal: it is not part of the public API, and it has no stability promise. That is Gleam's default for `internal_modules`, so `gleam.toml` needs no `internal_modules` line.

Inside `internal/`, a hidden module goes in the folder of the job it does. Public modules sit directly under `<package>/`. Users never import anything with `internal` in its path, so each hidden import shows that it is hidden.

```text illustration
src/dream_postgres/
  codec.gleam            public
  pool.gleam             public
  internal/
    codec/array.gleam    hidden
    driver/catalog.gleam hidden
```

### 8. CI checks the rules it can

Each package's CI builds the docs and fails when a public page shows `@internal`. That check covers rules 5 and 6.

### 9. Nothing is public without a use, and a test is not a use

Make something public only when a user needs it. A need that you planned for is a use. A test is not.

**Why:** you cannot take back a public name without breaking users. A public function for a test is also a shortcut around black-box testing. It tests the inside of the code, so the test breaks when the inside changes, and it does not show that a user gets the correct result.

#### Bad: a step of the parser is public, so that a test can reach it <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/public_api/headers_open.gleam#L13-L16"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
/// Public only so that a test can call it.
pub fn split_header(line: String) -> Result(#(String, String), Nil) {
  split_once(line, on: ":")
}
```

#### Good: the step is private <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/public_api/headers_closed.gleam#L7-L11"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
pub fn parse_headers(text: String) -> List(#(String, String)) {
  text
  |> split(on: "\n")
  |> filter_map(split_header)
}
```

The test calls `parse_headers` with a line such as `Host: localhost:3000`, and checks what comes back.

If no public call can reach the code that you want to test, the code is dead. Delete it.

Two more things have no use: a public type or field that nothing sets, and a second way to do the same thing.

## Before You Add a Public Name

- Which of the three sources shows that users need it? A test is not a source.
- What else will users do with this type that the package does not yet give them?
- Does the name follow the [Naming Conventions](naming-conventions.md)?
- Does a hidden type show anywhere in its signature?
