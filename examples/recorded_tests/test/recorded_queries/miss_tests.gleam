//// A lists test with no recording, for the guide. It runs only from the
//// output checks, which compare its report.

import dream_postgres/recorder.{Playback}
import dream_test/context.{setup}
import dream_test/matchers.{fail_with, succeed}
import dream_test/suite.{type TestSuite}
import dream_test/unit_context.{describe, it}
import gleam/string.{inspect}
import lists/list_model.{QueryFailed, get}
import recorded_queries/database_setup.{
  type App, describe_query_error, start_app, stop_app,
}

pub fn tests() -> TestSuite {
  describe(
    "Lists",
    setup(fn() { start_app(Playback, "lists") }, teardown: stop_app),
    [
      it("finds list 7", fn(app: App) {
        // Act
        let actual_value = get(7, app.services.database)

        // Assert
        check_lookup(actual_value)
      }),
    ],
  )
}

fn check_lookup(actual_value) {
  case actual_value {
    Ok(_list) -> Ok(succeed())
    // The failure message is the text of the miss
    Error(QueryFailed(error:)) -> Ok(fail_with(describe_query_error(error)))
    Error(error) -> Ok(fail_with(inspect(error)))
  }
}
