//// The services of the app: the subject of the job worker and the job
//// table. Both stay the same when the supervisor starts a new worker.

import gleam/erlang/process.{type Subject}
import job_table.{type JobTable}
import job_worker.{type Message}

/// The request handlers share the job worker and its status table.
pub type Services {
  /// Provide the job worker and its status table to the controllers.
  Services(worker: Subject(Message), table: JobTable)
}
