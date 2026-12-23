//// The job worker: one actor that takes jobs, keeps them in a queue with a
//// limit, runs each job in a linked process with a timeout, and cleans up
//// finished jobs on a timer. The state of each job is in the job table,
//// so a request reads it without a call to the worker.

import gleam/dynamic.{type Dynamic}
import gleam/dynamic/decode.{field, run, success}
import gleam/erlang/atom.{create}
import gleam/erlang/process.{
  type ExitMessage, type ExitReason, type Name, type Pid, type Subject,
  type Timer, Abnormal, ExitMessage, Killed, Normal, call, cancel_timer,
  demonitor_process, kill, new_selector, new_subject, select, select_map,
  select_specific_monitor, select_trapped_exits, selector_receive_forever, send,
  send_after, spawn, spawn_unlinked, subject_owner, trap_exits,
}
import gleam/int.{to_string}
import gleam/list.{append, each, filter, length}
import gleam/option.{type Option, None, Some}
import gleam/otp/actor.{
  type Initialised, type Next, type StartResult, continue, initialised,
  new_with_initialiser, on_message, returning, selecting, stop_abnormal,
}
import gleam/otp/supervision.{type ChildSpecification, Transient, restart}
import gleam/result
import gleam/set.{type Set, contains, insert, new}
import gleam/string.{inspect}
import job_table.{
  type Job, type JobState, type JobTable, Cancelled, Done, Failed, Job, Lost,
  Queued, Running, TimedOut, get_next_id, get_state_name, now_milliseconds,
}

/// Resource limits and dependencies supplied when the worker starts.
pub type Settings {
  /// Build the settings for this service.
  Settings(
    /// The work of one job: it gets the input and gives the result
    run_job: fn(String) -> String,
    /// How many jobs can wait while one job runs
    max_queued: Int,
    /// How long one job can run, in milliseconds
    job_timeout: Int,
    /// How often the worker removes finished jobs, in milliseconds. A
    /// finished job stays at least this long.
    cleanup_interval: Int,
    /// Where the worker writes what it does
    log: fn(String) -> Nil,
  )
}

/// A command or lifecycle event handled by the job worker.
pub type Message {
  /// Queue the input and reply to the waiting caller.
  Submit(input: String, reply: Subject(Result(Int, SubmitError)))
  /// Stop accepting work and notify the caller when shutdown completes.
  Stop(reply: Subject(Nil))
  /// Record the result delivered by the worker.
  JobFinished(id: Int, result: String)
  /// Handle a monitored process leaving the worker pool.
  JobExited(exit: ExitMessage)
  /// Enforce the deadline of a running job.
  JobTimedOut(id: Int)
  /// Remove results past their retention period.
  CleanUp
}

/// Why the worker could not accept a new job.
pub type SubmitError {
  /// `max_queued` jobs wait already
  QueueFull
  /// The worker stops after the job that runs now
  Stopping
  /// The worker did not answer in time, or it does not run
  NoAnswer
  /// The job table did not take the job
  NotSaved(reason: String)
}

type RunningJob {
  RunningJob(id: Int, pid: Pid, timer: Timer)
}

type State {
  State(
    settings: Settings,
    table: JobTable,
    /// The subject of the messages from the worker's own jobs and timers.
    /// Only this process of the worker receives from it.
    own: Subject(Message),
    /// The jobs that wait, oldest first. At most `max_queued` of them.
    queue: List(#(Int, String)),
    queued: Int,
    running: Option(RunningJob),
    /// The callers of `stop` that wait for the running job to finish
    stop_replies: List(Subject(Nil)),
    /// The jobs that ended, and whose exit message did not come yet
    ended_jobs: Set(Pid),
  )
}

/// The child specification of the worker for a supervisor. `Transient`:
/// the supervisor starts the worker again after a crash, and not after
/// `stop`.
///
/// ```gleam
/// import job_worker.{supervised}
///
/// pub fn preview(name, table, settings) {
///   supervised(name, table, settings)
/// }
/// ```
pub fn supervised(
  name: Name(Message),
  table: JobTable,
  settings: Settings,
) -> ChildSpecification(Subject(Message)) {
  supervision.worker(fn() { start(name, table, settings) })
  |> restart(Transient)
}

/// Starts the worker, registered under `name`
///
/// ```gleam
/// import job_worker.{start}
///
/// pub fn preview(name, table, settings) {
///   start(name, table, settings)
/// }
/// ```
pub fn start(
  name: Name(Message),
  table: JobTable,
  settings: Settings,
) -> StartResult(Subject(Message)) {
  new_with_initialiser(1000, fn(named) { initialise(named, table, settings) })
  |> actor.named(name)
  |> on_message(handle_message)
  |> actor.start
}

/// Gives `input` to the worker. Waits at most `within` milliseconds for
/// the id of the new job.
///
/// ```gleam
/// import job_worker.{submit}
///
/// pub fn preview(worker) {
///   submit(worker, "one two three", within: 2000)
/// }
/// ```
pub fn submit(
  worker: Subject(Message),
  input: String,
  within timeout: Int,
) -> Result(Int, SubmitError) {
  case run_worker(worker, timeout, Submit(input, _)) {
    Ok(result) -> result
    Error(Nil) -> Error(NoAnswer)
  }
}

/// Stops the worker after the job that runs now. The jobs that wait are
/// cancelled. Waits at most `within` milliseconds for the running job.
///
/// ```gleam
/// import job_worker.{stop}
///
/// pub fn preview(worker) {
///   stop(worker, within: 2000)
/// }
/// ```
pub fn stop(worker: Subject(Message), within timeout: Int) -> Result(Nil, Nil) {
  run_worker(worker, timeout, Stop)
}

fn initialise(
  named: Subject(Message),
  table: JobTable,
  settings: Settings,
) -> Result(Initialised(State, Message, Subject(Message)), String) {
  // The exit of a linked job becomes a message, and does not stop the worker
  trap_exits(True)
  let lost = set_unfinished_jobs_lost(table, settings)
  settings.log("the job worker started (lost jobs: " <> to_string(lost) <> ")")
  let own = new_subject()
  send_after(own, settings.cleanup_interval, CleanUp)
  let selector =
    new_selector()
    |> select(named)
    |> select(own)
    |> select_trapped_exits(JobExited)
  State(
    settings:,
    table:,
    own:,
    queue: [],
    queued: 0,
    running: None,
    stop_replies: [],
    ended_jobs: new(),
  )
  |> initialised
  |> selecting(selector)
  |> returning(named)
  |> Ok
}

/// A new worker after a crash of the old one: the jobs that waited or ran
/// in the old worker are gone, so their state becomes `Lost`.
fn set_unfinished_jobs_lost(table: JobTable, settings: Settings) -> Int {
  let now = now_milliseconds()
  let unfinished =
    load_jobs(table, settings)
    |> filter(fn(job) { job.finished_at == None })
  each(unfinished, fn(job) {
    save(table, settings, Job(id: job.id, state: Lost, finished_at: Some(now)))
  })
  length(unfinished)
}

fn handle_message(state: State, message: Message) -> Next(State, Message) {
  case message {
    Submit(input:, reply:) -> submit_job(state, input, reply)
    Stop(reply:) -> stop_worker(state, reply)
    JobFinished(id:, result:) -> finish_job(state, id, result)
    JobExited(exit:) -> handle_exit(state, exit)
    JobTimedOut(id:) -> time_out_job(state, id)
    CleanUp -> clean_up(state)
  }
}

fn submit_job(
  state: State,
  input: String,
  reply: Subject(Result(Int, SubmitError)),
) -> Next(State, Message) {
  let accepted = create_submission(state)
  case accepted {
    Ok(id) -> {
      save(
        state.table,
        state.settings,
        Job(id:, state: Queued, finished_at: None),
      )
      // The queue has at most `max_queued` jobs, so this append is short
      let state =
        State(
          ..state,
          queue: append(state.queue, [#(id, input)]),
          queued: state.queued + 1,
        )
        |> start_next_job
      send(reply, Ok(id))
      continue(state)
    }
    Error(error) -> {
      send(reply, Error(error))
      continue(state)
    }
  }
}

fn create_job_id(state: State) -> Result(Int, SubmitError) {
  get_next_id(state.table)
  |> result.map_error(fn(error) { NotSaved(inspect(error)) })
}

/// Starts the oldest job in the queue when no job runs
fn start_next_job(state: State) -> State {
  case state.running, state.stop_replies, state.queue {
    None, [], [#(id, input), ..rest] -> {
      let own = state.own
      let run_job = state.settings.run_job
      // Linked: the job ends when the worker ends. The worker traps
      // exits, so a crash of the job is a message.
      let pid = spawn(fn() { send(own, JobFinished(id, run_job(input))) })
      let timer = send_after(own, state.settings.job_timeout, JobTimedOut(id))
      save(
        state.table,
        state.settings,
        Job(id:, state: Running, finished_at: None),
      )
      state.settings.log("job " <> to_string(id) <> " started")
      State(
        ..state,
        queue: rest,
        queued: state.queued - 1,
        running: Some(RunningJob(id:, pid:, timer:)),
      )
    }
    _, _, _ -> state
  }
}

fn finish_job(state: State, id: Int, result: String) -> Next(State, Message) {
  case state.running {
    Some(running) if running.id == id -> {
      cancel_timer(running.timer)
      // Its normal exit message comes next
      let ended_jobs = insert(state.ended_jobs, running.pid)
      end_job(State(..state, ended_jobs:), id, Done(result))
    }
    // A late result of a job that timed out
    _ -> continue(state)
  }
}

fn time_out_job(state: State, id: Int) -> Next(State, Message) {
  case state.running {
    Some(running) if running.id == id -> {
      kill(running.pid)
      // Its exit message with the reason `Killed` comes next
      let ended_jobs = insert(state.ended_jobs, running.pid)
      end_job(State(..state, ended_jobs:), id, TimedOut)
    }
    // The job finished just before its timer
    _ -> continue(state)
  }
}

/// An exit message: from the running job, from a job that ended, or from
/// the supervisor that stops the worker
fn handle_exit(state: State, exit: ExitMessage) -> Next(State, Message) {
  let ExitMessage(pid:, reason:) = exit
  handle_worker_exit(state, pid, reason)
}

fn handle_worker_exit(state: State, pid, reason: ExitReason) {
  case state.running, contains(state.ended_jobs, pid) {
    Some(running), _ if running.pid == pid ->
      handle_running_exit(state, running, reason)
    _, True ->
      continue(State(..state, ended_jobs: set.delete(state.ended_jobs, pid)))
    // Not a job: the supervisor stops the worker. The running job ends too,
    // because it is linked.
    _, False -> exit_with(reason)
  }
}

fn exit_with(reason: ExitReason) -> Next(State, Message) {
  case reason {
    Normal -> actor.stop()
    Killed -> stop_abnormal("killed")
    Abnormal(reason:) -> exit_process(reason)
  }
}

/// Ends this process with `reason`, so the supervisor sees the reason that
/// it sent, for example `shutdown`
@external(erlang, "erlang", "exit")
fn exit_process(reason: Dynamic) -> Next(State, Message)

fn end_job(state: State, id: Int, job_state: JobState) -> Next(State, Message) {
  let now = now_milliseconds()
  save(
    state.table,
    state.settings,
    Job(id:, state: job_state, finished_at: Some(now)),
  )
  state.settings.log(
    "job " <> to_string(id) <> " " <> get_state_name(job_state),
  )
  let state = State(..state, running: None)
  case state.stop_replies {
    [] -> continue(start_next_job(state))
    replies -> stop_now(state, replies)
  }
}

/// The reason of a crash, as the status route shows it. A panic gives its
/// message.
fn format_exit(reason: ExitReason) -> String {
  case reason {
    Normal -> "the job ended with no result"
    Killed -> "the job was killed"
    Abnormal(reason:) -> format_abnormal(reason)
  }
}

fn format_abnormal(reason: Dynamic) -> String {
  let panic_message = {
    use message <- field(0, field(create("message"), decode.string, success))
    success(message)
  }
  case run(reason, panic_message) {
    Ok(message) -> message
    Error(problems) ->
      inspect(reason)
      <> " (cannot decode worker exit "
      <> inspect(problems)
      <> ")"
  }
}

fn stop_worker(state: State, reply: Subject(Nil)) -> Next(State, Message) {
  let replies = [reply, ..state.stop_replies]
  case state.running {
    Some(running) -> {
      state.settings.log(
        "stopping after job " <> to_string(running.id) <> " ends",
      )
      continue(State(..state, stop_replies: replies))
    }
    None -> stop_now(state, replies)
  }
}

/// Cancels the jobs that wait, answers each caller of `stop`, and ends the
/// worker with a normal exit
fn stop_now(state: State, replies: List(Subject(Nil))) -> Next(State, Message) {
  let now = now_milliseconds()
  each(state.queue, fn(queued) {
    let #(id, _input) = queued
    save(
      state.table,
      state.settings,
      Job(id:, state: Cancelled, finished_at: Some(now)),
    )
  })
  state.settings.log(
    "the job worker stopped (cancelled jobs: " <> to_string(state.queued) <> ")",
  )
  each(replies, send(_, Nil))
  actor.stop()
}

/// Removes the jobs that finished one `cleanup_interval` ago or before,
/// and sets the timer for the next cleanup
fn clean_up(state: State) -> Next(State, Message) {
  let limit = now_milliseconds() - state.settings.cleanup_interval
  let old_jobs =
    load_jobs(state.table, state.settings)
    |> filter(is_finished_before(_, limit))
  each(old_jobs, fn(job) { remove(state.table, state.settings, job.id) })
  case old_jobs {
    [] -> Nil
    _ ->
      state.settings.log(
        "removed finished jobs: " <> to_string(length(old_jobs)),
      )
  }
  send_after(state.own, state.settings.cleanup_interval, CleanUp)
  continue(state)
}

fn is_finished_before(job: Job, limit: Int) -> Bool {
  case job.finished_at {
    Some(time) -> time <= limit
    None -> False
  }
}

/// Writes `job` to the table. A failed write goes to the log.
fn save(table: JobTable, settings: Settings, job: Job) -> Nil {
  case job_table.save(table, job) {
    Ok(Nil) -> Nil
    Error(error) ->
      settings.log(
        "job " <> to_string(job.id) <> " was not saved: " <> inspect(error),
      )
  }
}

fn remove(table: JobTable, settings: Settings, id: Int) -> Nil {
  case job_table.delete(table, id) {
    Ok(Nil) -> Nil
    Error(error) ->
      settings.log(
        "job " <> to_string(id) <> " was not removed: " <> inspect(error),
      )
  }
}

/// Every job in the table. A failed read goes to the log, and gives no jobs.
fn load_jobs(table: JobTable, settings: Settings) -> List(Job) {
  case job_table.list(table) {
    Ok(jobs) -> jobs
    Error(error) -> {
      settings.log("the job table was not read: " <> inspect(error))
      []
    }
  }
}

/// Calls the worker, and waits at most `timeout` milliseconds. Gives
/// `Error(Nil)` at once when no worker is registered under the name.
fn run_worker(
  worker: Subject(Message),
  timeout: Int,
  make_message: fn(Subject(reply)) -> Message,
) -> Result(reply, Nil) {
  use _worker_pid <- result.try(subject_owner(worker))
  run_in_helper(fn() { call(worker, waiting: timeout, sending: make_message) })
}

/// Runs `work` in a new process that is not linked, and monitors it.
/// Returns `Error(Nil)` when that process ends without an answer: a call
/// that times out, or a worker that does not run. A late reply goes to
/// the helper, which has ended, so it never stays in the caller's mailbox.
fn run_in_helper(work: fn() -> a) -> Result(a, Nil) {
  let reply = new_subject()
  let helper = spawn_unlinked(fn() { send(reply, work()) })
  let monitor = process.monitor(helper)
  let result =
    new_selector()
    |> select_map(reply, Ok)
    |> select_specific_monitor(monitor, fn(_down) { Error(Nil) })
    |> selector_receive_forever
  demonitor_process(monitor)
  result
}

fn create_submission(state: State) {
  case state.stop_replies, state.queued >= state.settings.max_queued {
    [_, ..], _ -> Error(Stopping)
    [], True -> Error(QueueFull)
    [], False -> create_job_id(state)
  }
}

fn handle_running_exit(state: State, running: RunningJob, reason: ExitReason) {
  cancel_timer(running.timer)
  end_job(state, running.id, Failed(format_exit(reason)))
}
