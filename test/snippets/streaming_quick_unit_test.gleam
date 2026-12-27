//// Streaming quick reference: Testing Streaming
////
//// A dream_test unit test for a streaming response, as shown in
//// the Recipes section of docs/reference/streaming-api.md. The streaming snippet tests run it.

import dream/http/response.{Stream, create_stream_response}
import dream/http/status.{ok}
import dream_test/matchers.{be_equal, fail_with, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/list.{length}
import gleam/yielder.{map, range, to_list}

pub fn tests() -> TestSuite {
  describe("streaming", [
    it("yields expected chunks", fn() {
      // Arrange
      let stream =
        range(1, 3)
        |> map(int_to_byte)

      // Act
      let response =
        create_stream_response(ok, stream, "application/octet-stream")

      // Assert
      case response.body {
        Stream(chunks) ->
          to_list(chunks)
          |> length()
          |> should()
          |> be_equal(3)
          |> or_fail_with("Should have 3 chunks")
        _ -> Ok(fail_with("Expected Stream body"))
      }
    }),
  ])
}

fn int_to_byte(number: Int) -> BitArray {
  <<number:8>>
}
