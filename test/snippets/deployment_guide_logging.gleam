import gleam/io.{println}
import gleam/json.{type Json, object, string, to_string}
import gleam/time/calendar.{utc_offset}
import gleam/time/timestamp.{type Timestamp, system_time, to_rfc3339}

pub fn log_info(message: String, metadata: Json) -> Nil {
  format_info_line(message, metadata, system_time())
  |> println
}

pub fn format_info_line(
  message: String,
  metadata: Json,
  time: Timestamp,
) -> String {
  object([
    #("level", string("info")),
    #("message", string(message)),
    #("metadata", metadata),
    // ISO 8601 in UTC, for example 2026-01-31T09:30:00Z
    #("timestamp", string(to_rfc3339(time, utc_offset))),
  ])
  |> to_string
}
