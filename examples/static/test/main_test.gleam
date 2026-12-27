//// Contracts for main.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("main", [
    it("The running application answers GET /health/test/status with 200", fn() {
      // Act
      let actual =
        probe("dream_example_static", "main", 3000, "/health/test/status")

      // Assert
      actual
      |> should()
      |> be_equal(Ok(200))
      |> or_fail_with(
        "Expected The running application answers GET /health/test/status with 200",
      )
    }),
  ])
}

@external(erlang, "contract_boot", "probe")
fn probe(
  package: String,
  module: String,
  port: Int,
  path: String,
) -> Result(Int, String)
