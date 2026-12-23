//// BEAM guide: a supervisor starts a new process when one fails

import gleam/erlang/process.{type Name, type Subject, call, named_subject, send}
import gleam/otp/actor.{type StartResult, continue, named, on_message}
import gleam/otp/static_supervisor.{type Supervisor, OneForOne, add} as supervisor
import gleam/otp/supervision.{worker}

pub type CounterMessage {
  Increment(reply: Subject(Int))
}

/// A counter process, registered under `name`
pub fn start_counter(
  name: Name(CounterMessage),
) -> StartResult(Subject(CounterMessage)) {
  actor.new(0)
  |> named(name)
  |> on_message(fn(count, message) {
    case message {
      Increment(reply) -> {
        send(reply, count + 1)
        continue(count + 1)
      }
    }
  })
  |> actor.start
}

/// Starts the counter under a supervisor. When the counter fails, the
/// supervisor starts a new one under the same name.
pub fn start_app(name: Name(CounterMessage)) -> StartResult(Supervisor) {
  supervisor.new(OneForOne)
  |> add(worker(fn() { start_counter(name) }))
  |> supervisor.start
}

/// Asks the counter that has the name `name` to count one more
pub fn increment(name: Name(CounterMessage)) -> Int {
  call(named_subject(name), waiting: 1000, sending: Increment)
}
