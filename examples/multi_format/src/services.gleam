//// Application services for multi-format example

import database.{type DatabaseService, init_database}

/// Application services
pub type Services {
  /// Provide the database connection for product queries to the controllers.
  Services(database: DatabaseService)
}

/// Initialize all services
///
/// ```gleam
/// import services.{initialize_services}
///
/// pub fn configure_application() {
///   initialize_services()
/// }
/// ```
pub fn initialize_services() -> Services {
  let assert Ok(database_service) = init_database()
  Services(database: database_service)
}
