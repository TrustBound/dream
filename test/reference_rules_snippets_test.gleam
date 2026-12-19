//// Tests for the snippets in docs/reference/api-design.md,
//// docs/reference/public-api.md and docs/reference/naming-conventions.md.
////
//// Each test runs one snippet and checks what it gives. Three snippets are
//// only built, not run: api_design_pipe_http_client sends a real HTTP
//// request, and api_design_outcomes and public_api_alias_bad hold only a
//// type.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/option.{None, Some}
import snippets/api_design_app_data
import snippets/api_design_draft_type
import snippets/api_design_fact_once_bad
import snippets/api_design_fact_once_good
import snippets/api_design_join_bad
import snippets/api_design_one_shape_bad
import snippets/api_design_one_shape_good
import snippets/api_design_pipe_matchers
import snippets/api_design_subject_bad
import snippets/api_design_subject_good
import snippets/api_design_values_bad
import snippets/api_design_values_good
import snippets/api_design_worker_person
import snippets/api_design_worker_query
import snippets/naming_property
import snippets/naming_run
import snippets/public_api/headers_closed
import snippets/public_api/headers_open
import snippets/public_api_range
import snippets/public_api_vector

pub fn tests() -> TestSuite {
  describe("reference rule snippets", [
    it("a pipe with `_` saves the order", fn() {
      // Act
      let result =
        api_design_subject_bad.save(
          api_design_subject_bad.Order(id: 1),
          api_design_subject_bad.Connection,
        )

      // Assert
      result
      |> should()
      |> be_equal(Ok(api_design_subject_bad.Order(id: 1)))
      |> or_fail_with(
        "api_design_subject_bad should give Ok(api_design_subject_bad.Order(id: 1))",
      )
    }),
    it("a pipe with the order first saves the order", fn() {
      // Act
      let result =
        api_design_subject_good.save(
          api_design_subject_good.Order(id: 1),
          api_design_subject_good.Connection,
        )

      // Assert
      result
      |> should()
      |> be_equal(Ok(api_design_subject_good.Order(id: 1)))
      |> or_fail_with(
        "api_design_subject_good should give Ok(api_design_subject_good.Order(id: 1))",
      )
    }),
    it("the query pipe finds no user", fn() {
      // Act
      let result =
        api_design_worker_query.find_user(
          "ana@example.com",
          api_design_worker_query.Connection,
        )

      // Assert
      result
      |> should()
      |> be_equal(Ok(None))
      |> or_fail_with("api_design_worker_query should give Ok(None)")
    }),
    it("the person as `by:` approves the invoice", fn() {
      // Act
      let result =
        api_design_worker_person.approve(
          api_design_worker_person.Invoice(id: 1),
          api_design_worker_person.Billing,
          api_design_worker_person.Person(id: 1, organization: "acme"),
        )

      // Assert
      result
      |> should()
      |> be_equal(Ok(api_design_worker_person.Invoice(id: 1)))
      |> or_fail_with(
        "api_design_worker_person should give Ok(api_design_worker_person.Invoice(id: 1))",
      )
    }),
    it("the matcher pipe passes for a trimmed string", fn() {
      // Act
      let result = api_design_pipe_matchers.trims_whitespace()

      // Assert
      result
      |> should()
      |> be_equal(api_design_pipe_matchers.AssertionOk)
      |> or_fail_with(
        "api_design_pipe_matchers should give api_design_pipe_matchers.AssertionOk",
      )
    }),
    it("the organization twice still saves the report", fn() {
      // Act
      let result =
        api_design_fact_once_bad.save(
          api_design_fact_once_bad.Report(title: "q1"),
          api_design_fact_once_bad.Connection,
          api_design_fact_once_bad.Person(id: 1, organization: "globex"),
        )

      // Assert
      result
      |> should()
      |> be_equal(Ok(api_design_fact_once_bad.Report(title: "q1")))
      |> or_fail_with(
        "api_design_fact_once_bad should give Ok(api_design_fact_once_bad.Report(title: 'q1'))",
      )
    }),
    it("the person alone saves the report", fn() {
      // Act
      let result =
        api_design_fact_once_good.save(
          api_design_fact_once_good.Report(title: "q1"),
          api_design_fact_once_good.Connection,
          api_design_fact_once_good.Person(id: 1, organization: "acme"),
        )

      // Assert
      result
      |> should()
      |> be_equal(Ok(api_design_fact_once_good.Report(title: "q1")))
      |> or_fail_with(
        "api_design_fact_once_good should give Ok(api_design_fact_once_good.Report(title: 'q1'))",
      )
    }),
    it("the joined value approves the invoice", fn() {
      // Act
      let result =
        api_design_join_bad.approve(
          api_design_join_bad.Invoice(id: 1),
          api_design_join_bad.Billing,
          api_design_join_bad.Person(id: 1, organization: "acme"),
        )

      // Assert
      result
      |> should()
      |> be_equal(Ok(api_design_join_bad.Invoice(id: 1)))
      |> or_fail_with(
        "api_design_join_bad should give Ok(api_design_join_bad.Invoice(id: 1))",
      )
    }),
    it("the three calls with three labels each run", fn() {
      // Act
      let result =
        api_design_one_shape_bad.handle(
          api_design_one_shape_bad.Billing,
          7,
          api_design_one_shape_bad.InvoiceRequest(amount: 100),
          api_design_one_shape_bad.Person(id: 1, organization: "acme"),
        )

      // Assert
      result
      |> should()
      |> be_equal([Nil, Nil, Nil])
      |> or_fail_with("api_design_one_shape_bad should give [Nil, Nil, Nil]")
    }),
    it("the three calls of one shape each run", fn() {
      // Act
      let result =
        api_design_one_shape_good.handle(
          api_design_one_shape_good.Billing,
          7,
          api_design_one_shape_good.InvoiceRequest(amount: 100),
          api_design_one_shape_good.Person(id: 1, organization: "acme"),
        )

      // Assert
      result
      |> should()
      |> be_equal([Nil, Nil, Nil])
      |> or_fail_with("api_design_one_shape_good should give [Nil, Nil, Nil]")
    }),
    it("a reminder with a time is added to the config", fn() {
      // Act
      let result =
        api_design_draft_type.reminder(
          name: "digest",
          to: api_design_draft_type.Topic(name: "digest_due"),
        )
        |> api_design_draft_type.daily_at(hour: 9, minute: 0)
        |> api_design_draft_type.add_reminder(
          api_design_draft_type.Config(reminder_names: []),
          _,
        )

      // Assert
      result
      |> should()
      |> be_equal(api_design_draft_type.Config(reminder_names: ["digest"]))
      |> or_fail_with(
        "api_design_draft_type should give api_design_draft_type.Config(reminder_names: ['digest'])",
      )
    }),
    it("a topic named as text subscribes", fn() {
      // Act
      let result = api_design_values_bad.subscribe_receipts()

      // Assert
      result
      |> should()
      |> be_equal(Nil)
      |> or_fail_with("api_design_values_bad should give Nil")
    }),
    it("a topic passed as a value subscribes", fn() {
      // Act
      let result = api_design_values_good.subscribe_receipts()

      // Assert
      result
      |> should()
      |> be_equal(Nil)
      |> or_fail_with("api_design_values_good should give Nil")
    }),
    it("the digest reminder reaches every organization the app loads", fn() {
      // Act
      let result =
        api_design_app_data.digest_reminder(api_design_app_data.Connection)

      // Assert
      result
      |> should()
      |> be_equal(api_design_app_data.Reminder(
        name: "digest",
        topic: api_design_app_data.Topic(name: "digest_due"),
        audience: api_design_app_data.Audience(organization_ids: [
          "acme",
          "globex",
        ]),
      ))
      |> or_fail_with(
        "api_design_app_data should give api_design_app_data.Reminder(name: 'digest', topic: api_design_app_data.Topic(name: 'digest_due'), audience: api_design_app_data.Audience(organization_ids: ['acme', 'globex']))",
      )
    }),
    it("a vector gives its numbers and its size back", fn() {
      // Act
      let result = public_api_vector.numbers_and_size([1.0, 2.0])

      // Assert
      result
      |> should()
      |> be_equal(Ok(#([1.0, 2.0], 2)))
      |> or_fail_with("public_api_vector should give Ok(#([1.0, 2.0], 2))")
    }),
    it("both header parsers read each name and value", fn() {
      // Arrange
      let text = "Host: localhost:3000\nbroken line\nAccept: text/html"

      // Act
      let result = #(
        headers_open.parse_headers(text),
        headers_closed.parse_headers(text),
      )

      // Assert
      result
      |> should()
      |> be_equal(
        #([#("Host", " localhost:3000"), #("Accept", " text/html")], [
          #("Host", " localhost:3000"),
          #("Accept", " text/html"),
        ]),
      )
      |> or_fail_with("both parsers skip the broken line")
    }),
    it("a range from today starts on that day", fn() {
      // Act
      let result =
        public_api_range.describe_start(public_api_range.from_today(3))

      // Assert
      result
      |> should()
      |> be_equal("from day 3")
      |> or_fail_with("public_api_range should give 'from day 3'")
    }),
    it("each property reader gives its property", fn() {
      // Act
      let result =
        naming_property.error_facts(
          naming_property.PostgresError(
            constraint: Some("users_email_key"),
            code: Some("23505"),
          ),
          naming_property.MigrateError(
            path: Some("add_notes.sql"),
            line: Some(4),
          ),
        )

      // Assert
      result
      |> should()
      |> be_equal(#(
        Some("users_email_key"),
        Some("23505"),
        Some("add_notes.sql"),
        Some(4),
      ))
      |> or_fail_with(
        "naming_property should give #(Some('users_email_key'), Some('23505'), Some('add_notes.sql'), Some(4))",
      )
    }),
    it("each run function runs to its end", fn() {
      // Act
      let result =
        naming_run.run_all(
          naming_run.Connection,
          naming_run.Transaction(connection: naming_run.Connection),
          naming_run.Settings(folder: "db"),
          naming_run.Database(url: "postgres://localhost/app"),
        )

      // Assert
      result
      |> should()
      |> be_equal(#(Ok(Nil), Ok(1)))
      |> or_fail_with("naming_run should give #(Ok(Nil), Ok(1))")
    }),
  ])
}
