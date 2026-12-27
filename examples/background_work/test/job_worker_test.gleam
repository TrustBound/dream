//// Contracts for job_worker.

import app.{start, stop}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import job_worker.{Settings, submit}
import report.{summarise}

pub fn tests() -> TestSuite {
  describe("job_worker", [
    it("The worker acknowledges the first job with its identifier", fn() {
      // Arrange
      let settings =
        Settings(
          run_job: summarise,
          max_queued: 5,
          job_timeout: 5000,
          cleanup_interval: 60_000,
          log: fn(_) { Nil },
        )
      let assert Ok(instance) = start("contract_jobs_worker", settings)
      let app = instance.services

      // Act
      let actual = {
        let result = submit(app.worker, "Hello", within: 5000)
        stop(instance)
        result
      }

      // Assert
      actual
      |> should()
      |> be_equal(Ok(1))
      |> or_fail_with(
        "Expected The worker acknowledges the first job with its identifier",
      )
    }),
  ])
}
