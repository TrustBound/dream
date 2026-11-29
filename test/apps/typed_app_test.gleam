//// Tests for the snippets of the typed_app app, run against its route table.

import dream/dream
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import gleam/option.{None}
import snippets/typed_app
import snippets/typed_app/context.{MyContext}

pub fn tests() -> UnitTest {
  describe("typed_app", [
    it("Dream type example server has the custom context", fn() {
      // Arrange
      let app = typed_app.create_server()

      // Act
      let context = dream.get_context(app)

      // Assert
      context
      |> should()
      |> equal(MyContext(request_id: "", user: None))
      |> or_fail_with(
        "context should be MyContext(request_id: \"\", user: None)",
      )
    }),
  ])
}
