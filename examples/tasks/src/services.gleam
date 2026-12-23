//// Dependencies shared across requests in the tasks application.

import config.{type Config}
import dream_postgres/pool.{type Connection}
import services/database

/// The request handlers share the database connection for projects, tasks and tags.
pub type Services {
  /// Provide the database connection for projects, tasks and tags to the controllers.
  Services(database: Connection)
}

/// Initialize services with config
///
/// ```gleam
/// import services.{initialize}
///
/// pub fn configure_application(config) {
///   initialize(config)
/// }
/// ```
pub fn initialize(_config: Config) -> Services {
  let database = database.initialize()
  Services(database: database)
}
