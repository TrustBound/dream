//// Contracts for job_table.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import job_table.{get_next_id, new}

pub fn tests() -> TestSuite {
  describe("job_table", [
    it("The first allocated identifier is one", fn() {
      // Arrange
      let assert Ok(table) = new("contract_job_ids")

      // Act
      let actual = get_next_id(table)

      // Assert
      actual
      |> should()
      |> be_equal(Ok(1))
      |> or_fail_with("Expected The first allocated identifier is one")
    }),
  ])
}
