import config.{type Config}
import dream_postgres/pool.{type Connection}
import services/database

pub type Services {
  Services(db: Connection)
}

/// Initialize services with config
pub fn initialize(_cfg: Config) -> Services {
  let db = database.initialize()
  Services(db: db)
}
