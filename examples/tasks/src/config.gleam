//// Configuration management

import dream_config/loader.{describe, get, get_int, get_required, load_dotenv}
import gleam/result.{map_error, try, unwrap}

/// The database URL and network address of the task application.
pub type Config {
  /// Build the task server settings from environment values.
  Config(database_url: String, host: String, port: Int)
}

/// Load configuration from environment variables
///
/// ```gleam
/// import config.{load}
///
/// pub fn preview() {
///   load()
/// }
/// ```
pub fn load() -> Result(Config, String) {
  // Load .env file if present
  let _ = load_dotenv()

  // Get required DATABASE_URL
  use database_url <- try(
    get_required("DATABASE_URL")
    |> map_error(describe),
  )

  // Get optional values with defaults
  let host = get("HOST") |> unwrap("0.0.0.0")
  let port = get_int("PORT") |> unwrap(3000)

  Ok(Config(database_url: database_url, host: host, port: port))
}
