//// What the controllers of the links app need, made one time from the
//// configuration.

import gleam/uri.{type Uri}
import links/configuration.{type Configuration}
import links/signing_key.{type SigningKey}

/// The request handlers share the public site URL and its signing key.
pub type Services {
  /// Provide the public site URL and its signing key to the controllers.
  Services(site_url: Uri, signing_key: SigningKey)
}

/// The services of the app. The port is for the server, not for a
/// controller, so the services do not hold it.
///
/// ```gleam
/// import links/services.{build_from_configuration}
///
/// pub fn configure_application(configuration) {
///   build_from_configuration(configuration)
/// }
/// ```
pub fn build_from_configuration(configuration: Configuration) -> Services {
  Services(
    site_url: configuration.site_url,
    signing_key: configuration.signing_key,
  )
}
