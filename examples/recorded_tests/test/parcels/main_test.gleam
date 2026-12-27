//// Contracts for parcels/main.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("parcels/main", [
    it("The running application answers GET /missing-route with 404", fn() {
      // Act
      let actual =
        probe(
          "dream_example_recorded_tests",
          "parcels@main",
          3000,
          "/missing-route",
        )

      // Assert
      actual
      |> should()
      |> be_equal(Ok(404))
      |> or_fail_with(
        "Expected The running application answers GET /missing-route with 404",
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
