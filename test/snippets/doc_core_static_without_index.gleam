//// Example for the doc of `static.without_index`.

import dream/controllers/static.{type Config, default_config, remove_index}

pub fn no_index_config() -> Config(context, services) {
  // serve_index: False
  default_config()
  |> remove_index()
}
