//// Architecture reference: dream_json
////
//// Encodes optional fields as their value or as null.

import dream_json/json_encoders.{optional_int, optional_string}
import gleam/json.{object, to_string}
import gleam/option.{type Option}

pub type Profile {
  Profile(email: Option(String), age: Option(Int))
}

pub fn profile_to_json(profile: Profile) -> String {
  object([
    #("email", optional_string(profile.email)),
    #("age", optional_int(profile.age)),
  ])
  |> to_string()
}
