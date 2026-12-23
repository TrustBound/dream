//// The settings of the links app. `load` reads them one time, at startup,
//// and gives one typed value. No other module reads the environment.

import dream_config/loader.{
  type ConfigError, type LoadError, NotSet, describe_load_error, get_int,
  get_required, load_dotenv,
}
import gleam/int
import gleam/option.{Some}
import gleam/result.{map_error, replace_error, try}
import gleam/uri.{type Uri, parse}
import links/signing_key.{type SigningKey, TooShort}

/// Validated port, site URL and signing key for the links server.
pub type Configuration {
  /// Build a configuration after validating each setting.
  Configuration(port: Int, site_url: Uri, signing_key: SigningKey)
}

/// Why the app cannot start. No variant holds the value of a setting, so
/// an error message cannot leak a secret.
pub type ConfigurationError {
  /// The settings file could not be read as a valid environment.
  EnvFileInvalid(error: LoadError)
  /// A setting could not be parsed as its declared type.
  SettingInvalid(error: ConfigError)
  /// The port is outside the range of usable TCP ports.
  PortOutOfRange(port: Int)
  /// The site URL cannot serve as the base of a public link.
  SiteUrlInvalid
  /// The configured secret cannot be used to sign links.
  SigningKeyTooShort(length: Int)
}

/// The port when `PORT` is not set.
pub const default_port = 3000

/// Loads `.env` (when the file exists), then reads every setting.
///
/// ```gleam
/// import links/configuration.{load}
///
/// pub fn preview() {
///   load()
/// }
/// ```
pub fn load() -> Result(Configuration, ConfigurationError) {
  use _ <- try(load_dotenv() |> map_error(EnvFileInvalid))
  use port <- try(read_port())
  use site_url <- try(read_site_url())
  use signing_key <- try(read_signing_key())
  Ok(Configuration(port:, site_url:, signing_key:))
}

/// The message for an error. It names the setting, never its value.
///
/// ```gleam
/// import links/configuration.{format_error}
///
/// pub fn preview(error) {
///   format_error(error)
/// }
/// ```
pub fn format_error(error: ConfigurationError) -> String {
  case error {
    EnvFileInvalid(error:) -> describe_load_error(error)
    SettingInvalid(error:) -> loader.describe(error)
    PortOutOfRange(port:) ->
      "PORT must be from 1 to 65535, not " <> int.to_string(port)
    SiteUrlInvalid ->
      "SITE_URL must be an http or https URL with a host and no path"
    SigningKeyTooShort(length:) ->
      "SIGNING_KEY must have at least "
      <> int.to_string(signing_key.minimum_length)
      <> " characters, not "
      <> int.to_string(length)
  }
}

/// The settings for the startup log. The signing key shows as `[hidden]`.
///
/// ```gleam
/// import links/configuration.{describe}
///
/// pub fn preview(configuration) {
///   describe(configuration)
/// }
/// ```
pub fn describe(configuration: Configuration) -> String {
  "port: "
  <> int.to_string(configuration.port)
  <> ", site URL: "
  <> uri.to_string(configuration.site_url)
  <> ", signing key: [hidden]"
}

/// `PORT` is optional. When it is set, it must be a port number.
fn read_port() -> Result(Int, ConfigurationError) {
  case get_int("PORT") {
    Ok(port) -> validate_port(port)
    Error(NotSet(_)) -> Ok(default_port)
    Error(error) -> Error(SettingInvalid(error))
  }
}

fn validate_port(port: Int) -> Result(Int, ConfigurationError) {
  case is_valid_port(port) {
    True -> Ok(port)
    False -> Error(PortOutOfRange(port:))
  }
}

/// `SITE_URL` is required: the address that starts each share link.
fn read_site_url() -> Result(Uri, ConfigurationError) {
  use text <- try(get_required("SITE_URL") |> map_error(SettingInvalid))
  parse(text)
  |> replace_error(SiteUrlInvalid)
  |> try(validate_site_url)
}

/// The URL must have an http or https scheme, a host, and no path.
fn validate_site_url(site_url: Uri) -> Result(Uri, ConfigurationError) {
  case site_url.scheme, site_url.host, site_url.path {
    Some("https"), Some(_), "" | Some("https"), Some(_), "/" -> Ok(site_url)
    Some("http"), Some(_), "" | Some("http"), Some(_), "/" -> Ok(site_url)
    _, _, _ -> Error(SiteUrlInvalid)
  }
}

/// `SIGNING_KEY` is required, and it is a secret.
fn read_signing_key() -> Result(SigningKey, ConfigurationError) {
  use text <- try(get_required("SIGNING_KEY") |> map_error(SettingInvalid))
  signing_key.new(text)
  |> map_error(fn(error) {
    let TooShort(length:) = error
    SigningKeyTooShort(length:)
  })
}

fn is_valid_port(port: Int) -> Bool {
  port >= 1 && port <= 65_535
}
