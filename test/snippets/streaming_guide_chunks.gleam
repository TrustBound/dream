//// Streaming guide: chunk sizes
////
//// Streams with small and large chunks, as shown in the "Use Appropriate
//// Buffer Sizes" and "Chunk Sizing" sections of docs/guides/streaming.md.

import gleam/bit_array.{concat, from_string}
import gleam/int.{to_string}
import gleam/yielder.{
  type Yielder, from_list, map, range, repeat, sized_chunk, take,
}

// Small chunks: one line per chunk, for a real-time feel
pub fn create_line_stream() -> Yielder(BitArray) {
  range(1, 1000)
  |> map(number_to_line)
}

// Larger chunks: 100 lines per chunk, for efficiency
pub fn create_batched_line_stream() -> Yielder(BitArray) {
  create_line_stream()
  |> sized_chunk(into: 100)
  |> map(concat)
}

// Small chunks: more responsive, more overhead
pub fn create_tiny_chunks(data: BitArray) -> Yielder(BitArray) {
  repeat(data)
  |> take(1000)
}

// Large chunks: less responsive, more efficient
pub fn group_chunks(stream: Yielder(BitArray)) -> Yielder(BitArray) {
  stream
  |> sized_chunk(into: 64)
  |> map(concat)
}

// Chunks that follow the data: one chunk per database row
pub fn create_row_chunks(rows: List(String)) -> Yielder(BitArray) {
  from_list(rows)
  |> map(from_string)
}

fn number_to_line(number: Int) -> BitArray {
  from_string(to_string(number) <> "\n")
}
