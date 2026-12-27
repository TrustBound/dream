//// Tests for `port_ffi.free_port`, the one helper that gives each server
//// test its TCP port.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/erlang/process.{type Subject, new_subject, receive, send, spawn}
import gleam/list.{each, length, repeat, unique}

pub fn tests() -> TestSuite {
  describe("port_ffi", [
    it("gives a different port to each of 200 concurrent callers", fn() {
      // Arrange
      let caller_count = 200
      let ports_subject = new_subject()
      let start_subject = new_subject()
      repeat(Nil, caller_count)
      |> each(fn(_caller) {
        spawn(fn() {
          let go = new_subject()
          send(start_subject, go)
          let _ = receive(go, 5000)
          send(ports_subject, free_port())
        })
      })
      let go_subjects = receive_all(start_subject, caller_count, [])

      // Act
      each(go_subjects, fn(go) { send(go, Nil) })
      let ports = receive_all(ports_subject, caller_count, [])

      // Assert
      #(length(ports), length(unique(ports)))
      |> should()
      |> be_equal(#(caller_count, caller_count))
      |> or_fail_with("Expected 200 distinct ports from 200 concurrent callers")
    }),
  ])
}

fn receive_all(
  subject: Subject(value),
  count: Int,
  received: List(value),
) -> List(value) {
  case count {
    0 -> received
    _ -> receive_next_port(subject, count, received)
  }
}

@external(erlang, "port_ffi", "free_port")
fn free_port() -> Int

fn receive_next_port(
  subject: Subject(value),
  count: Int,
  received: List(value),
) {
  case receive(subject, 5000) {
    Ok(value) -> receive_all(subject, count - 1, [value, ..received])
    Error(Nil) -> received
  }
}
