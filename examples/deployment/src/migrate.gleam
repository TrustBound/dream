//// The migrations of the app. Docker Compose runs them before the app
//// starts, with `gleam run -m migrate -- migrate`. They read DATABASE_URL.

import dream_migrate/cli.{run_command_line}
import dream_migrate/postgres.{postgres}
import dream_migrate/settings.{command, settings}
import dream_postgres/config.{NoTimeout, query_timeout}
import dream_postgres/error.{describe_error}
import dream_postgres/url.{parse_database_url}
import envoy
import gleam/io
import gleam/result

pub fn main() -> Nil {
  let database =
    envoy.get("DATABASE_URL")
    |> result.replace_error("DATABASE_URL is not set")
    |> result.try(fn(url) {
      parse_database_url(url) |> result.map_error(describe_error)
    })
  case database {
    Ok(config) ->
      run_command_line(
        settings() |> command("gleam run -m migrate --"),
        config |> query_timeout(NoTimeout) |> postgres,
      )
    Error(reason) -> {
      io.println_error("The migrations did not run: " <> reason)
      halt(1)
    }
  }
}

@external(erlang, "erlang", "halt")
fn halt(status: Int) -> Nil
