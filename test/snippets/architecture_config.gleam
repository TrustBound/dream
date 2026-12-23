//// Architecture reference: dream_config
////
//// Loads the app configuration from the environment and an optional .env
//// file.

import dream_config/loader.{
  describe, describe_load_error, get_int, get_required, load_dotenv,
}
import gleam/result.{map_error, try, unwrap}

pub type AppConfig {
  AppConfig(database_url: String, port: Int)
}

pub fn load_config() -> Result(AppConfig, String) {
  use _ <- try(load_dotenv() |> map_error(describe_load_error))
  use database_url <- try(get_required("DATABASE_URL") |> map_error(describe))
  let port = get_int("PORT") |> unwrap(3000)
  Ok(AppConfig(database_url: database_url, port: port))
}
