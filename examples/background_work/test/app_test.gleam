//// Contracts for app.

import app.{start, stop}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import job_table.{list}
import job_worker.{Settings}
import report.{summarise}

pub fn tests() -> TestSuite {
  describe("app", [
    it("Startup creates an empty job table", fn() {
      // Arrange
      let settings =
        Settings(
          run_job: summarise,
          max_queued: 5,
          job_timeout: 5000,
          cleanup_interval: 60_000,
          log: fn(_) { Nil },
        )
      let assert Ok(instance) = start("contract_jobs_start", settings)
      let app = instance.services

      // Act
      let actual = {
        let jobs = list(app.table)
        stop(instance)
        jobs
      }

      // Assert
      actual
      |> should()
      |> be_equal(Ok([]))
      |> or_fail_with("Expected Startup creates an empty job table")
    }),
  ])
}
