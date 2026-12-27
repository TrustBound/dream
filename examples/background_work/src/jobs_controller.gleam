//// `POST /jobs` gives a job to the worker and answers at once.
//// `GET /jobs/:id` reads the state of a job from the job table.

import dream/context.{type EmptyContext}
import dream/http/error.{error_to_status_code}
import dream/http/header.{add_header}
import dream/http/params.{require_int}
import dream/http/request.{type Request, InvalidUtf8, ReadFailed}
import dream/http/response.{type Response, Response, create_json_response}
import dream/http/status.{
  accepted, bad_request, internal_server_error, not_found, ok,
  service_unavailable,
}
import gleam/int
import gleam/json.{object}
import gleam/option.{None, Some}
import gleam/string.{inspect}
import job_table.{type Job, Done, Failed, get_state_name, lookup}
import job_worker.{NoAnswer, NotSaved, QueueFull, Stopping}
import services.{type Services}

/// `POST /jobs` with the input of the job as the body
///
/// ```gleam
/// import jobs_controller.{create}
///
/// pub fn handle_request(request, context, services) {
///   create(request, context, services)
/// }
/// ```
pub fn create(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case request.get_body_as_string(request) {
    Error(ReadFailed(_)) ->
      create_json_response(
        bad_request,
        format_error_json("The body could not be read"),
      )
    Error(InvalidUtf8) ->
      create_json_response(
        bad_request,
        format_error_json("The body is not text"),
      )
    Ok(input) -> submit(services, input)
  }
}

/// `GET /jobs/:id`
///
/// ```gleam
/// import jobs_controller.{show}
///
/// pub fn handle_request(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  case require_int(request, "id") {
    Error(reason) ->
      create_json_response(
        error_to_status_code(reason),
        format_error_json("The id must be a number"),
      )
    Ok(id) -> handle_show_job(services, id)
  }
}

fn submit(services: Services, input: String) -> Response {
  case job_worker.submit(services.worker, input, within: 1000) {
    Ok(id) -> create_json_response(accepted, format_accepted_json(id))
    Error(QueueFull) ->
      busy("The job queue is full. Try again in a few seconds.")
    Error(Stopping) -> busy("The job worker is stopping.")
    Error(NoAnswer) -> busy("The job worker did not answer.")
    Error(NotSaved(reason:)) -> busy("The job was not saved: " <> reason)
  }
}

/// 503 with `retry-after`: the server is too busy now, for each client
fn busy(message: String) -> Response {
  let response =
    create_json_response(service_unavailable, format_error_json(message))
  Response(
    ..response,
    headers: add_header(response.headers, "retry-after", "5"),
  )
}

fn handle_show_job(services: Services, id: Int) -> Response {
  case lookup(services.table, id) {
    Ok(Some(job)) -> create_json_response(ok, format_job_json(job))
    Ok(None) ->
      create_json_response(
        not_found,
        format_error_json("No job " <> int.to_string(id)),
      )
    Error(error) ->
      create_json_response(
        internal_server_error,
        format_error_json("The job table was not read: " <> inspect(error)),
      )
  }
}

fn format_accepted_json(id: Int) -> String {
  object([
    #("id", json.int(id)),
    #("status_url", json.string("/jobs/" <> int.to_string(id))),
  ])
  |> json.to_string
}

fn format_job_json(job: Job) -> String {
  let result = get_job_result(job)
  object([
    #("id", json.int(job.id)),
    #("state", json.string(get_state_name(job.state))),
    ..result
  ])
  |> json.to_string
}

fn format_error_json(message: String) -> String {
  object([#("error", json.string(message))])
  |> json.to_string
}

fn get_job_result(job: Job) {
  case job.state {
    Done(result:) -> [#("result", json.string(result))]
    Failed(reason:) -> [#("reason", json.string(reason))]
    _ -> []
  }
}
