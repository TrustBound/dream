//// Contracts for jobs_controller.

import app.{start, stop}
import contract_request.{make_request}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import job_worker.{Settings}
import jobs_controller.{show}
import report.{summarise}

pub fn tests() -> TestSuite {
  describe("jobs_controller", [
    it("A status lookup needs a numeric identifier", fn() {
      // Arrange
      let settings =
        Settings(
          run_job: summarise,
          max_queued: 5,
          job_timeout: 5000,
          cleanup_interval: 60_000,
          log: fn(_) { Nil },
        )
      let assert Ok(instance) = start("contract_jobs_request", settings)
      let app = instance.services
      let request = make_request(Get, "/")

      // Act
      let actual = {
        let code = show(request, EmptyContext, app).status
        stop(instance)
        code
      }

      // Assert
      actual
      |> should()
      |> be_equal(400)
      |> or_fail_with("Expected A status lookup needs a numeric identifier")
    }),
  ])
}
