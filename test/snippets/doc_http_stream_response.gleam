import dream/http/response.{create_stream_response}
import dream/http/status.{ok}
import gleam/yielder.{from_list, map}

pub type Services {
  Services(user_names: List(String))
}

pub fn export_users(_request, _context, services: Services) {
  let user_stream =
    services.user_names
    |> from_list
    |> map(user_to_csv_row)
    |> map(fn(row) { <<row:utf8>> })

  create_stream_response(ok, user_stream, "text/csv")
}

fn user_to_csv_row(name: String) -> String {
  name <> "\n"
}
