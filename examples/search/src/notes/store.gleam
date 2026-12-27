//// The system of record of the notes: an actor that keeps them in memory.
//// A real app keeps them in its database. The search index is a copy of
//// this store, so the store answers first and the index follows.

import gleam/dict.{type Dict, get, insert}
import gleam/erlang/process.{type Subject, new_subject, receive, send}
import gleam/otp/actor.{type Next, type StartError, continue, on_message}
import gleam/result.{flatten, map, replace, replace_error, unwrap}

/// A note, with the ID that the store gave it
pub type Note {
  /// A persisted note with its assigned identifier.
  Note(id: Int, title: String, body: String)
}

/// The title and the body of a note that a client sends
pub type Draft {
  /// The content supplied before the store assigns a note identifier.
  Draft(title: String, body: String)
}

/// Why the application could not retrieve or change a note.
pub type StoreError {
  /// No note has this ID
  NoteNotFound(id: Int)
  /// The store did not answer within the wait time
  StoreDidNotAnswer
}

/// The note store. Keep it in the services of the app.
pub opaque type Store {
  Store(subject: Subject(Message))
}

type Message {
  Create(draft: Draft, reply: Subject(Result(Note, StoreError)))
  Update(id: Int, draft: Draft, reply: Subject(Result(Note, StoreError)))
  Delete(id: Int, reply: Subject(Result(Note, StoreError)))
  Stop
}

type State {
  State(next_id: Int, notes: Dict(Int, Note))
}

/// How long a request waits for the store, in milliseconds
const wait_milliseconds = 1000

/// Starts an empty store. The first note gets the ID 1.
///
/// ```gleam
/// import notes/store.{start}
///
/// pub fn preview() {
///   start()
/// }
/// ```
pub fn start() -> Result(Store, StartError) {
  actor.new(State(next_id: 1, notes: dict.new()))
  |> on_message(handle_message)
  |> actor.start
  |> map(fn(started) { Store(subject: started.data) })
}

/// Stops the store. Its notes go away with it.
///
/// ```gleam
/// import notes/store.{stop}
///
/// pub fn preview(store) {
///   stop(store)
/// }
/// ```
pub fn stop(store: Store) -> Nil {
  send(store.subject, Stop)
}

/// Keeps a new note, and gives it with its ID
///
/// ```gleam
/// import notes/store.{create}
///
/// pub fn preview(store, draft) {
///   create(store, draft)
/// }
/// ```
pub fn create(store: Store, draft: Draft) -> Result(Note, StoreError) {
  ask(store, Create(draft:, reply: _))
}

/// Changes the title and the body of the note with `id`
///
/// ```gleam
/// import notes/store.{update}
///
/// pub fn change_example(store, draft) {
///   update(store, 7, draft)
/// }
/// ```
pub fn update(store: Store, id: Int, draft: Draft) -> Result(Note, StoreError) {
  ask(store, Update(id:, draft:, reply: _))
}

/// Removes the note with `id`, and gives the note that it removed
///
/// ```gleam
/// import notes/store.{delete}
///
/// pub fn change_example(store) {
///   delete(store, 7)
/// }
/// ```
pub fn delete(store: Store, id: Int) -> Result(Note, StoreError) {
  ask(store, Delete(id:, reply: _))
}

fn ask(
  store: Store,
  message: fn(Subject(Result(Note, StoreError))) -> Message,
) -> Result(Note, StoreError) {
  let reply = new_subject()
  send(store.subject, message(reply))
  receive(reply, within: wait_milliseconds)
  |> replace_error(StoreDidNotAnswer)
  |> flatten
}

fn handle_message(state: State, message: Message) -> Next(State, Message) {
  case message {
    Create(draft:, reply:) -> handle_creation(state, draft, reply)
    Update(id:, draft:, reply:) -> handle_update(state, id, draft, reply)
    Delete(id:, reply:) -> handle_removal(state, id, reply)
    Stop -> actor.stop()
  }
}

/// The state with the changed note in it. A note that is not found
/// changes nothing.
fn keep(state: State, found: Result(Note, StoreError)) -> State {
  found
  |> map(fn(note) { State(..state, notes: insert(state.notes, note.id, note)) })
  |> unwrap(state)
}

fn handle_creation(state: State, draft: Draft, reply) {
  let note = Note(id: state.next_id, title: draft.title, body: draft.body)
  send(reply, Ok(note))
  continue(State(
    next_id: state.next_id + 1,
    notes: insert(state.notes, note.id, note),
  ))
}

fn handle_update(state: State, id: Int, draft: Draft, reply) {
  let found =
    get(state.notes, id)
    |> replace_error(NoteNotFound(id:))
    |> replace(Note(id:, title: draft.title, body: draft.body))
  send(reply, found)
  continue(keep(state, found))
}

fn handle_removal(state: State, id: Int, reply) {
  let found = get(state.notes, id) |> replace_error(NoteNotFound(id:))
  send(reply, found)
  continue(State(..state, notes: dict.delete(state.notes, id)))
}
