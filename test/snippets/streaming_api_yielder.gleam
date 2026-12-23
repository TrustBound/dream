//// Streaming API reference: yielder operations on streams
////
//// Common ways to transform, filter, count, limit and join streams.

import gleam/bit_array.{byte_size, from_string}
import gleam/yielder.{
  type Yielder, append, filter, fold, from_list, map, single, take,
}

pub fn uppercase_stream(stream: Yielder(BitArray)) -> Yielder(BitArray) {
  stream
  |> map(uppercase_chunk)
}

pub fn remove_empty_chunks(stream: Yielder(BitArray)) -> Yielder(BitArray) {
  stream
  |> filter(is_non_empty_chunk)
}

pub fn count_total_bytes(stream: Yielder(BitArray)) -> Int {
  stream
  |> fold(0, add_chunk_size)
}

pub fn take_first_chunks(stream: Yielder(BitArray)) -> Yielder(BitArray) {
  stream
  |> take(100)
}

pub fn create_csv_stream(names: List(String)) -> Yielder(BitArray) {
  let header = single(<<"name\n":utf8>>)
  let rows =
    from_list(names)
    |> map(to_csv_row)

  append(header, rows)
}

fn uppercase_chunk(chunk: BitArray) -> BitArray {
  uppercase_bytes(chunk, <<>>)
}

fn uppercase_bytes(remaining: BitArray, uppercased: BitArray) -> BitArray {
  case remaining {
    <<byte, rest:bytes>> ->
      uppercase_bytes(rest, <<uppercased:bits, uppercase_byte(byte)>>)
    _ -> uppercased
  }
}

// Only the ASCII letters a to z change. Every byte of a multi-byte UTF-8
// character is 128 or more, so a character split across two chunks is kept.
fn uppercase_byte(byte: Int) -> Int {
  case is_lowercase_ascii(byte) {
    True -> byte - 32
    False -> byte
  }
}

fn is_non_empty_chunk(chunk: BitArray) -> Bool {
  byte_size(chunk) > 0
}

fn add_chunk_size(total: Int, chunk: BitArray) -> Int {
  total + byte_size(chunk)
}

fn to_csv_row(name: String) -> BitArray {
  from_string(name <> "\n")
}

fn is_lowercase_ascii(byte: Int) -> Bool {
  byte >= 97 && byte <= 122
}
