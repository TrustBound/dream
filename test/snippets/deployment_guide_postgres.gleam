import dream_postgres/config.{type Config, default_config, pool_size}

pub fn create_database_config() -> Config {
  default_config()
  // Adjust based on load
  |> pool_size(15)
}
