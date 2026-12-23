//// Contracts for migrate.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("migrate", [
    it("Migration refuses to run without a database URL", fn() {
      // Act
      let actual = missing_database("dream_example_multi_format")

      // Assert
      actual
      |> should()
      |> be_equal(#(1, "The migrations did not run: DATABASE_URL is not set"))
      |> or_fail_with(
        "Expected Migration refuses to run without a database URL",
      )
    }),
  ])
}

@external(erlang, "contract_boot", "missing_database")
fn missing_database(package: String) -> #(Int, String)
