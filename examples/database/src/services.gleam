//// Database Services
////
//// Application-specific services for the database example

import database.{type DatabaseService, init_database}

/// Application services
pub type Services {
  /// Provide the PostgreSQL connection to the controllers.
  Services(database: DatabaseService)
}

/// Initialize all services
/// Uses assert to panic if initialization fails - adjust for production use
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
