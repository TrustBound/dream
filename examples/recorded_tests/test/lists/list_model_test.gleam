//// Contracts for lists/list_model.

import dream_postgres/recorder.{Playback}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import lists/list_model.{ShoppingList, create}
import recorded_queries/database_setup.{start_app, stop_app}

pub fn tests() -> TestSuite {
  describe("lists/list_model", [
    it("Creating the first list preserves item order", fn() {
      // Arrange
      let assert Ok(app) = start_app(Playback, "lists")

      // Act
      let actual = {
        let outcome =
          create("Groceries", ["Milk", "Eggs"], app.services.database)
        let assert Ok(Nil) = stop_app(app)
        outcome
      }

      // Assert
      actual
      |> should()
      |> be_equal(Ok(ShoppingList(1, "Groceries", ["Milk", "Eggs"])))
      |> or_fail_with("Expected Creating the first list preserves item order")
    }),
  ])
}
