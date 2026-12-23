//// API design rule 3: build with a pipe, end with one call. This is the
//// request builder of dream_http_client.

import dream_http_client/client.{
  add_header, host, method, new, path, scheme, send,
}
import gleam/http.{Get, Https}

pub fn load_user(token: String) {
  new()
  |> method(Get)
  |> scheme(Https)
  |> host("api.example.com")
  |> path("/users/123")
  |> add_header("Authorization", "Bearer " <> token)
  |> send()
}
