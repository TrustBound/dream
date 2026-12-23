//// The secret key that signs share links. The type is opaque: code
//// outside this module can sign with the key, but it cannot read the key.

import gleam/bit_array.{base16_encode, from_string}
import gleam/crypto.{Sha256, hmac}
import gleam/string.{lowercase}

/// Key material that has passed the minimum length check.
pub opaque type SigningKey {
  SigningKey(bytes: BitArray)
}

/// A shorter key is too easy to guess.
pub const minimum_length = 32

/// Why a text cannot be a signing key. The error holds the length of the
/// text, never the text.
pub type SigningKeyError {
  /// The supplied key contains too few bytes.
  TooShort(length: Int)
}

/// The signing key from `text`, when it has `minimum_length` characters or
/// more.
///
/// ```gleam
/// import links/signing_key.{new}
///
/// pub fn preview() {
///   new("Hello")
/// }
/// ```
pub fn new(text: String) -> Result(SigningKey, SigningKeyError) {
  let length = string.length(text)
  case length >= minimum_length {
    True -> Ok(SigningKey(bytes: from_string(text)))
    False -> Error(TooShort(length:))
  }
}

/// The HMAC-SHA256 signature of `message`, as lowercase hex.
///
/// ```gleam
/// import links/signing_key.{sign}
///
/// pub fn preview(key) {
///   sign(key, "Item not found")
/// }
/// ```
pub fn sign(key: SigningKey, message: String) -> String {
  hmac(from_string(message), Sha256, key.bytes)
  |> base16_encode
  |> lowercase
}
