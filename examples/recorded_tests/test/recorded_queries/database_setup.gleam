//// The setup and the teardown of the lists suites: a query recorder, and
//// the services of the app with the connection that it makes.

import dream_errors.{type Error}
import dream_postgres/codec.{text}
import dream_postgres/config.{add_secret_column, record}
import dream_postgres/error.{type PostgresError, format_error}
import dream_postgres/pool.{start_pool, stop_pool}
import dream_postgres/recorder.{
  type Mode, Playback, Record, create_sql_and_parameters_key, match_on, mode,
  recorder, start_recorder,
}
import dream_postgres/url.{parse_database_url}
import envoy.{get}
import gleam/result.{map_error, try}
import lists/services.{type Services, Services}

/// What each lists test gets: the services of the app.
pub type App {
  App(services: Services)
}

/// The database of `make record`. Only a record run connects to it.
const database_url =
  "postgresql://dream:dream@localhost:5441/lists?sslmode=disable"

/// `RECORDER_MODE=record gleam test` records. With no `RECORDER_MODE`,
/// the tests play back, so CI needs no database.
pub fn recorder_mode() -> Result(Mode, String) {
  case get("RECORDER_MODE") {
    Ok("record") -> Ok(Record)
    Ok("playback") | Error(Nil) -> Ok(Playback)
    Ok(other) ->
      Error("RECORDER_MODE must be record or playback, not " <> other)
  }
}

/// Starts a recorder that keeps the queries in
/// `test/recordings/queries/<name>.json`, and connects through it.
pub fn start_app(recorder_mode: Mode, name: String) -> Result(App, String) {
  {
    use test_recorder <- try(
      recorder(file: "test/recordings/queries/" <> name <> ".json")
      |> mode(recorder_mode)
      // Each request must be the next recorded one, with the same SQL and
      // the same parameters
      |> match_on(create_sql_and_parameters_key)
      |> start_recorder,
    )
    use config <- try(parse_database_url(database_url))
    // In playback mode, nothing connects to the database
    use database <- try(
      config
      // The file never holds a share token
      |> add_secret_column("share_token", text, with: "[hidden]")
      |> record(test_recorder)
      |> start_pool,
    )
    Ok(App(services: Services(database:)))
  }
  |> map_error(format_error)
}

/// Stops the connection, and with it the recorder, which writes the
/// recording in record mode.
pub fn stop_app(app: App) -> Result(Nil, String) {
  stop_pool(app.services.database)
  Ok(Nil)
}

/// The text of a query error: for a query that the recording has no
/// answer to, the text names the SQL.
pub fn describe_query_error(error: Error(PostgresError)) -> String {
  format_error(error)
}
