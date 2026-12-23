//// The migrations of the app. Docker Compose runs them before the app
//// starts, with `gleam run -m migrate -- migrate`. They read DATABASE_URL.

import dream_migrate/cli.{run_command_line}
import dream_migrate/postgres.{postgres}
import dream_migrate/settings.{command, settings}
import dream_postgres/config.{NoTimeout, set_query_timeout}
import dream_postgres/error.{format_error}
import dream_postgres/url.{parse_database_url}
import envoy.{get}
import gleam/io.{println_error}
import gleam/result.{map_error, replace_error, try}

/// Run the migration command selected by the caller against the configured database.
///
/// ```gleam
/// import migrate.{main}
///
/// pub fn run_migrations() {
///   main()
/// }
/// ```
pub fn main() -> Nil {
  let database =
    get("DATABASE_URL")
    |> replace_error("DATABASE_URL is not set")
    |> try(fn(url) { parse_database_url(url) |> map_error(format_error) })
  case database {
    Ok(config) ->
      run_command_line(
        settings() |> command("gleam run -m migrate --"),
        config |> set_query_timeout(NoTimeout) |> postgres,
      )
    Error(reason) -> {
      println_error("The migrations did not run: " <> reason)
      halt(1)
    }
  }
}

@external(erlang, "erlang", "halt")
fn halt(status: Int) -> Nil
