//// BEAM guide: slow work in a request, and the same work in a worker

import dream/http/request.{type Request, get_query_param}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{accepted, ok}
import gleam/erlang/process.{type Subject, send}
import gleam/option.{unwrap}
import gleam/otp/actor.{type StartResult, continue, new, on_message, start}

pub type Services {
  Services(send_email: fn(String) -> Nil, mailer: Subject(String))
}

/// Wrong: the client waits until the email is sent
pub fn signup_and_wait(
  request: Request,
  _context,
  services: Services,
) -> Response {
  let address = get_query_param(request.query, "email") |> unwrap("")
  services.send_email(address)
  create_text_response(ok, "Welcome!")
}

/// Fix: give the email to the mailer process and answer at once
pub fn signup(request: Request, _context, services: Services) -> Response {
  let address = get_query_param(request.query, "email") |> unwrap("")
  send(services.mailer, address)
  create_text_response(accepted, "Welcome! Look for our email.")
}

/// The mailer process: it sends one email for each address it gets
pub fn start_mailer(
  send_email: fn(String) -> Nil,
) -> StartResult(Subject(String)) {
  new(Nil)
  |> on_message(fn(state, address) {
    send_email(address)
    continue(state)
  })
  |> start
}
