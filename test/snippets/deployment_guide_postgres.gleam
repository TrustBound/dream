import dream_postgres/config.{type Config, default_config, set_pool_size}

pub fn create_database_config() -> Config {
  default_config()
  // Adjust based on load
  |> set_pool_size(15)
}
