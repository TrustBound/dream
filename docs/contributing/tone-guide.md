# Documentation Tone Guide

This guide defines the voice, tone, and style for Dream documentation. It's for contributors writing or reviewing docs.

---

## Our Philosophy

Dream's documentation should be:

1. **Helpful** - Exists to accomplish tasks, not showcase cleverness
2. **Honest** - Acknowledge tradeoffs and limitations
3. **Respectful** - Of readers' time, and of every other tool, project and person

---

## Voice by Document Type

### README & Marketing

**Audience:** Skeptics evaluating Dream  
**Goal:** Make the case for Dream  
**Tone:** Confident, plain, specific

✅ **Do:**
- Make strong claims backed by evidence
- Use memorable, concrete examples
- Show working code quickly
- Include real-world metrics and case studies
- Be honest about tradeoffs

❌ **Don't:**
- Speak badly of another tool, project or person, also as a joke
- Use vague superiority claims ("better," "faster" without context)
- Use sarcasm

**Examples:**

✅ **Good (specific, memorable):**
```markdown
The BEAM was built for massive concurrency and fault tolerance. 
WhatsApp handles 2.8M connections per server. Discord serves 
12M+ concurrent users with a 5-person team.
```

✅ **Good (says what the reader gets):**
```markdown
Each controller receives its database connection as a parameter.
You can see where it comes from in the function signature.
```

✅ **Good (honest about tradeoffs):**
```markdown
Gleam is young. The ecosystem is small. You won't find a package 
for everything. But you get types that actually work and a runtime 
built for the web.
```

❌ **Avoid (vague negativity):**
```markdown
Tired of servers that fall over? Dream actually works in production.
```

❌ **Avoid (attacking users):**
```markdown
If you still use another language, you're doing it wrong.
```

---

### Quickstart & Getting Started

**Audience:** New users trying Dream for first time  
**Goal:** Working code in a few minutes  
**Tone:** Direct, encouraging, minimal explanation

✅ **Do:**
- Show working code immediately
- Minimal explanation before code
- Clear "what to expect" statements
- Link to deeper explanations

❌ **Don't:**
- Explain concepts before showing code
- Assume prior Gleam knowledge
- Skip any setup steps
- Use jokes or sarcasm

**Example:**

✅ **Good:** Show code immediately, explain briefly after:
```markdown
Create your project:

> gleam new hello_dream
> gleam add dream

Replace src/hello_dream.gleam with [complete working example]

Run: gleam run
Visit http://localhost:3000

Explanation: This creates a router, defines a controller, 
and starts a server. [Link to concepts]
```

❌ **Avoid:** Long explanations before showing any code:
```markdown
Before we begin, it's important to understand that Dream 
uses a composable architecture based on...

[10 minutes of explanation]

Now let's write some code.
```

---

### Tutorials

**Audience:** People learning by building  
**Goal:** Step-by-step understanding  
**Tone:** Patient teacher

✅ **Do:**
- Show complete working code each step
- Explain what after showing the code
- Explain why after explaining what
- Use consistent formatting
- Recap what was learned
- Encourage and guide

❌ **Don't:**
- Make jokes about common mistakes
- Skip "obvious" steps
- Use sarcasm
- Editorialize about other approaches
- Make learners feel inadequate

**Example:**

✅ **Good:**
````markdown
Step 3: Create the Model

Create `src/models/user.gleam`:

```gleam
import dream/http/error.{type Error, InternalServerError}

pub fn get(db: Connection, id: Int) -> Result(User, Error) {
  case sql.get_user(db, id) {
    Ok(returned) -> extract_first_user(returned)
    Error(_) -> Error(InternalServerError("Database error"))
  }
}
```

This function:
1. Takes a database connection explicitly (no globals)
2. Calls the generated SQL function
3. Converts the database row to our domain type
4. Returns a Result for error handling

**Why explicit parameters?** Without them, you'd need globals 
or process dictionary, neither of which are type-safe in Gleam.
````

❌ **Avoid:**
```markdown
Unlike frameworks where you have no idea where your DB connection
comes from, we pass it explicitly like adults:

pub fn get(db: Connection, id: Int) -> Result(User, Error)

See? Not that hard.
```

---

### Guides (How-To)

**Audience:** Developers solving specific problems  
**Goal:** Working solution quickly  
**Tone:** Direct, practical, copy-paste ready

✅ **Do:**
- Start with problem statement
- Complete working examples
- Note common pitfalls
- Link to related docs
- Be straightforward and helpful

❌ **Don't:**
- Philosophize before showing code
- Require reading other guides first
- Bury the solution
- Use sarcasm

**Example:**

✅ **Good:**
```markdown
# Authentication with JWT

This guide shows you how to add JWT authentication to your Dream app.

You'll implement:
- Login endpoint that issues tokens
- Middleware that verifies tokens
- Custom context that holds the authenticated user

## Prerequisites
- [Custom context](../learn/03-adding-auth.md) understanding
- `gleam add jwt` installed

## Step 1: Define your context

[Complete, working code]
```

---

### API Reference

**Audience:** Looking up specific function/type  
**Goal:** Quick lookup  
**Tone:** Technical, precise, zero personality

✅ **Do:**
- Type signature first
- One-sentence description
- Minimal working example
- Document parameters and return values
- Note any panics or errors

❌ **Don't:**
- Add jokes or commentary
- Explain concepts (link to guides instead)
- Be verbose

**Example:**

✅ **Good:**
````gleam
/// Match a path against a pattern and extract parameters.
///
/// Returns the extracted parameters if the path matches the pattern,
/// or `None` if it doesn't.
///
/// ## Examples
///
/// ```gleam
/// match_path("/users/:id", "/users/123")
/// // -> Some([#("id", "123")])
/// ```
pub fn match_path(
  pattern: String,
  path: String,
) -> Option(List(#(String, String)))
````

❌ **Avoid:**
```gleam
/// This is how Dream's router works its magic! Well, not magic
/// really - just good old-fashioned pattern matching. You give
/// it a pattern like "/users/:id" and it'll extract that :id
/// for you. Pretty neat, huh?
```

---

### Comparison & Positioning

**Audience:** Evaluating Dream vs alternatives  
**Goal:** Help make informed decision  
**Tone:** Honest, specific, fair

✅ **Do:**
- State what Dream is good at
- State what Dream is NOT good at
- Compare on specific dimensions
- Be fair to alternatives
- Say what Dream does, and let the reader compare

❌ **Don't:**
- Speak badly of another tool, also as a joke
- Make Dream sound perfect for everything
- Use vague claims
- Cherry-pick comparisons
- Attack users of other tools

**Examples:**

✅ **Good (specific comparison):**
```markdown
### Type Safety
- **Dream:** Compile-time verification via Gleam's type system
- **Phoenix:** Runtime verification with Dialyzer specs
- **Tradeoff:** Dream catches parameter mismatches at compile time, 
  Phoenix offers faster prototyping with macros
```

✅ **Good (honest about ecosystem):**
```markdown
### Ecosystem
- **Dream:** New, small ecosystem (2024)
- **Phoenix:** Mature, large ecosystem (2014+)
- **Reality:** Phoenix has more libraries and community resources. 
  Dream has simpler interop and fewer concepts to learn.
```

✅ **Good (says what Dream does):**
```markdown
### Developer Experience
A Dream controller is a function. It takes a request, a context and
services, and it returns a response. What you learn about functions
and types in Gleam is what you use in Dream.
```

❌ **Avoid (a joke about another tool):**
```markdown
The other framework works like magic, until you need to debug it.
```

❌ **Avoid (attacking users):**
```markdown
People who use that framework don't understand type safety.
```

---

## Never Speak Badly of Others

Do not speak badly of another library, tool, project, company or person. This includes jokes and sarcasm about them. It applies to docs, code comments, commit messages, issues, pull requests and release notes.

Coding humor has one place: the "Note to Future Engineer" in a commit message. The person who reads that note probably just went through some pain with the code. The joke tells them that we get it, because we were there too. It can be sarcastic about the code, the bug or the situation, but never about a person, a project or a tool.

**Why:** many readers use those tools, and some of them built them. A joke at their expense loses their trust, and it tells the reader nothing about Dream.

State the fact and the reason.

❌ **Avoid:**
> The old client's API is a mess, so we wrote our own.

✅ **Good:**
> We replace the old client so that we can return the full error code of PostgreSQL.

You can still say what another tool does differently. Be exact, name the tradeoff, and say where the other tool is the better choice.

### The Test

**Would the people who made that tool agree that the sentence is true and fair?** If not, rewrite it.

---

## Writing Guidelines

### Code Examples

**All code must be:**
- ✅ Complete (runnable as-is or clearly marked as partial)
- ✅ Tested (actually runs without errors)
- ✅ Formatted (use `gleam format`)
- ✅ Minimal (no unnecessary complexity)

**Format:**

````markdown
Create `src/example.gleam`:

```gleam
// Complete, working code here
import dream/router

pub fn example() {
  // ...
}
```

This code does X by doing Y.
````

### Explanations

**Structure:**
1. Show the code
2. Explain what it does
3. Explain why it matters
4. Link to deeper concepts

**Example:**

````markdown
```gleam
pub fn get(db: Connection, id: Int) -> Result(User, Error)
```

This function takes a database connection explicitly as a parameter.

**Why explicit parameters?** Without them, you'd need globals or 
process dictionary, neither of which are type-safe in Gleam.

See [Lesson 2: Building an API](../learn/02-building-api.md) for more on Services and [Lesson 3: Adding Auth](../learn/03-adding-auth.md) for custom context.
````

### Headings

Use consistent heading levels:

- `#` - Page title (one per page)
- `##` - Major sections  
- `###` - Subsections
- `####` - Rarely needed

### Links

**Do:**
- ✅ Link to other docs when mentioning concepts
- ✅ Use descriptive link text
- ✅ Use relative paths within docs
- ✅ Test that links work

**Don't:**
- ❌ Use "click here" or "this link"
- ❌ Link to external sites that might break
- ❌ Leave broken links

**Good:**
```markdown
See [Adding Auth](../learn/03-adding-auth.md) for details.
```

**Bad:**
```markdown
Click [here](../learn/03-adding-auth.md) for more info.
```

---

## Common Pitfalls

### ❌ The Defensive Rant

```markdown
Unlike literally every other web framework that hides
everything from you...
```

### ✅ Make Your Case Positively

```markdown
Dream uses explicit function parameters for dependencies. This 
means you can trace exactly where your database connection comes 
from by reading the code.
```

---

### ❌ The Inside Joke

```markdown
Remember the last time your autoloader failed you? Yeah, we
don't do that here. 😎
```

### ✅ State Benefits Clearly

```markdown
Dream has no autoloading. All imports are explicit at the top 
of each file. This makes code easier to navigate and prevents 
load-order issues.
```

---

### ❌ Vague Claims

```markdown
Dream is more scalable and provides better developer experience.
```

### ✅ Specific and Measurable

```markdown
Dream runs on the BEAM, which can handle millions of concurrent 
connections per server. The type system catches parameter 
mismatches at compile time rather than in production.
```

---

### ❌ Burying the Code

```markdown
## Understanding Models

In Dream, models follow the repository pattern, which is a 
well-established architectural pattern from Domain-Driven Design...

[5 paragraphs later]

Here's an example:
```

### ✅ Code First, Explain After

````markdown
## Models

Here's a typical model:

```gleam
import dream/http/error.{type Error, InternalServerError}

pub fn get(db: Connection, id: Int) -> Result(User, Error) {
  case sql.get_user(db, id) {
    Ok(returned) -> extract_first_user(returned)
    Error(_) -> Error(InternalServerError("Database error"))
  }
}
```

This is the repository pattern: functions that handle data access 
and return domain types.
````

---

## Review Checklist

Before submitting documentation, check:

### Tone
- [ ] Would this be helpful when I'm frustrated and stuck?
- [ ] Does it say nothing bad about another tool, project or person, also not as a joke?
- [ ] Is it free of sarcasm?
- [ ] Am I being fair to alternatives?
- [ ] Is this helpful first, clever never?

### Content
- [ ] Can someone skim this and get value?
- [ ] Most important information first?
- [ ] Code examples complete and runnable?
- [ ] Explained why, not just what?
- [ ] Links work and point to real files?

### Technical
- [ ] Code actually runs?
- [ ] Code is formatted (`gleam format`)?
- [ ] Spelling and grammar checked?
- [ ] Appropriate tone for document type?

---

## Questions to Ask When Reviewing

Use these to evaluate any documentation:

1. **Is this true?** No exaggerations or unverified claims
2. **Is this helpful?** Does it help accomplish something?
3. **Is this fair?** Honest about tradeoffs?
4. **Is this clear?** Understandable without prior Dream knowledge?
5. **Is this kind?** Makes people feel welcome?

---

## Goals

Dream's documentation should make readers feel:

✅ **Capable** - "I can build this"  
✅ **Informed** - "I understand how this works"  
✅ **Confident** - "This is the right tool for my needs"

Not:

❌ **Defensive** - "Why are you attacking my stack?"  
❌ **Inadequate** - "I'm not smart enough for this"  
❌ **Sold to** - "Stop marketing at me"

---

## When in Doubt

**Be helpful. Be honest. Be kind.**

The goal is always to help someone accomplish something, not to showcase how clever we are.

---

## See Also

- [Contributing Index](index.md) - Overview of documentation contributing
- [contributing.md](contributing.md) - Code contribution guidelines
- [Design Principles](../reference/design-principles.md) - Dream's philosophy

