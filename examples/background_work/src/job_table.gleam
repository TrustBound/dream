//// The table of jobs: two ETS tables from `dream_ets`, one for the jobs
//// and one for the next id. The worker writes them, and each request
//// reads them. The process that makes them owns them, so they live as
//// long as that process, also when the worker crashes.

import dream_ets/config.{key, value}
import dream_ets/encoders.{int_decoder, int_encoder}
import dream_ets/helpers.{create_counter, increment}
import dream_ets/operations.{get, set, values}
import dream_ets/table.{type EtsError, type Table}
import gleam/dynamic.{type Dynamic, nil, properties}
import gleam/dynamic/decode.{type Decoder, failure, field, optional, success}
import gleam/erlang/atom.{type Atom}
import gleam/option.{type Option, None, Some}
import gleam/result

/// The state of a job, as the status route shows it
pub type JobState {
  /// The job is waiting for a worker slot.
  Queued
  /// A worker has started the job.
  Running
  /// The job completed and produced the enclosed result.
  Done(result: String)
  /// The worker reported why processing failed.
  Failed(reason: String)
  /// The execution deadline elapsed before the job finished.
  TimedOut
  /// The worker exited without reporting an outcome.
  Lost
  /// The job was cancelled before it could complete.
  Cancelled
}

/// The state and completion time of one submission.
pub type Job {
  /// `finished_at` is the monotonic time in milliseconds when the job left
  /// the worker, or `None` while it waits or runs
  Job(id: Int, state: JobState, finished_at: Option(Int))
}

/// Shared storage for jobs and their identifiers.
pub opaque type JobTable {
  JobTable(jobs: Table(Int, Job), ids: Table(String, Int))
}

/// Makes the two tables, named after `name`. The process that calls this
/// owns them.
///
/// ```gleam
/// import job_table.{new}
///
/// pub fn preview() {
///   new("Alex")
/// }
/// ```
pub fn new(name: String) -> Result(JobTable, EtsError) {
  use jobs <- result.try(
    config.new(name <> "_jobs")
    |> key(int_encoder, int_decoder())
    |> value(encode_job, job_decoder())
    |> config.create,
  )
  use ids <- result.map(create_counter(name <> "_ids"))
  JobTable(jobs:, ids:)
}

/// The next free id. The ids go up by one and never come back.
///
/// ```gleam
/// import job_table.{get_next_id}
///
/// pub fn load_example(table) {
///   get_next_id(table)
/// }
/// ```
pub fn get_next_id(table: JobTable) -> Result(Int, EtsError) {
  increment(table.ids, "last_id")
}

/// Adds `job`, or puts it in the place of the job with the same id
///
/// ```gleam
/// import job_table.{save}
///
/// pub fn preview(table, job) {
///   save(table, job)
/// }
/// ```
pub fn save(table: JobTable, job: Job) -> Result(Nil, EtsError) {
  set(table.jobs, job.id, job)
}

/// Find the job with this identifier, if it is still in the table.
///
/// ```gleam
/// import job_table.{lookup}
///
/// pub fn load_example(table) {
///   lookup(table, 7)
/// }
/// ```
pub fn lookup(table: JobTable, id: Int) -> Result(Option(Job), EtsError) {
  get(table.jobs, id)
}

/// Read the jobs currently kept in the table.
///
/// ```gleam
/// import job_table.{list}
///
/// pub fn load_example(table) {
///   list(table)
/// }
/// ```
pub fn list(table: JobTable) -> Result(List(Job), EtsError) {
  values(table.jobs)
}

/// Remove the stored status of a job.
///
/// ```gleam
/// import job_table.{delete}
///
/// pub fn change_example(table) {
///   delete(table, 7)
/// }
/// ```
pub fn delete(table: JobTable, id: Int) -> Result(Nil, EtsError) {
  operations.delete(table.jobs, id)
}

/// The monotonic time in milliseconds. Use it only to measure durations.
///
/// ```gleam
/// import job_table.{now_milliseconds}
///
/// pub fn preview() {
///   now_milliseconds()
/// }
/// ```
pub fn now_milliseconds() -> Int {
  get_monotonic_time(atom.create("millisecond"))
}

/// The name of `state` in the JSON of the status route
///
/// ```gleam
/// import job_table.{get_state_name}
///
/// pub fn load_example(state) {
///   get_state_name(state)
/// }
/// ```
pub fn get_state_name(state: JobState) -> String {
  case state {
    Queued -> "queued"
    Running -> "running"
    Done(_) -> "done"
    Failed(_) -> "failed"
    TimedOut -> "timed_out"
    Lost -> "lost"
    Cancelled -> "cancelled"
  }
}

@external(erlang, "erlang", "monotonic_time")
fn get_monotonic_time(unit: Atom) -> Int

fn get_state_detail(state: JobState) -> String {
  case state {
    Done(result:) -> result
    Failed(reason:) -> reason
    _ -> ""
  }
}

fn parse_state(name: String, detail: String) -> Result(JobState, Nil) {
  case name {
    "queued" -> Ok(Queued)
    "running" -> Ok(Running)
    "done" -> Ok(Done(detail))
    "failed" -> Ok(Failed(detail))
    "timed_out" -> Ok(TimedOut)
    "lost" -> Ok(Lost)
    "cancelled" -> Ok(Cancelled)
    _ -> Error(Nil)
  }
}

fn encode_job(job: Job) -> Dynamic {
  let finished_at = case job.finished_at {
    Some(time) -> dynamic.int(time)
    None -> nil()
  }
  properties([
    #(dynamic.string("id"), dynamic.int(job.id)),
    #(dynamic.string("state"), dynamic.string(get_state_name(job.state))),
    #(dynamic.string("detail"), dynamic.string(get_state_detail(job.state))),
    #(dynamic.string("finished_at"), finished_at),
  ])
}

fn job_decoder() -> Decoder(Job) {
  use id <- field("id", decode.int)
  use name <- field("state", decode.string)
  use detail <- field("detail", decode.string)
  use finished_at <- field("finished_at", optional(decode.int))
  case parse_state(name, detail) {
    Ok(state) -> success(Job(id:, state:, finished_at:))
    Error(Nil) -> failure(Job(id:, state: Lost, finished_at:), "JobState")
  }
}
