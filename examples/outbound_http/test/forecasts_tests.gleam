//// The tests of the guide "Call another API from a controller". Each
//// suite starts the fake forecast service and the app on localhost, and
//// sends real HTTP requests to the app.

import dream/context.{EmptyContext}
import dream/servers/mist/server.{
  type ServerHandle, context, router, server, services, start_with_handle, stop,
}
import dream_http_client/client.{
  type HttpResponse, type SendError, RequestError, ResponseError, host, new,
  scheme, timeout, transport_error_to_string,
}
import dream_test/context.{setup} as _
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit
import dream_test/unit_context.{describe, it}
import fake_forecast_service.{start}
import forecast_service.{ServiceFailed, base_request, get_forecast}
import gleam/erlang/process.{type Subject, new_subject, receive, spawn}
import gleam/http.{type Method, Get, Http, Post, method_to_string}
import gleam/int.{to_string}
import gleam/list.{map}
import gleam/result.{map_error, replace_error, try}
import gleam/string.{inspect, join, trim_end}
import router.{create_router}
import services.{type Services, Services}
import simplifile.{describe_error, read}

/// The fake service and the app of a suite.
pub type Servers {
  Servers(service: ServerHandle, app: ServerHandle)
}

const service_port = 19_880

const app_port = 19_881

/// The services of the app in the tests: the fake service on `port`, and
/// a timeout of 300 ms, so that the test of a slow service is fast.
pub fn test_services(port: Int) -> Services {
  Services(
    forecasts: base_request(Http, "localhost", port)
    |> timeout(300),
  )
}

pub fn tests() -> TestSuite {
  describe("Forecasts", setup(start_servers, teardown: stop_servers), [
    it("answers the forecast of a city as JSON", fn(_servers) {
      // Act
      let actual_value = ask(app_port, Get, "/forecasts/oslo")

      // Assert
      actual_value
      |> should
      |> be_equal(#(200, "{\"city\":\"oslo\",\"high\":4,\"low\":-2}"))
      |> or_fail_with("GET /forecasts/oslo should answer the forecast")
    }),
    it("answers 404 for a city that the service does not know", fn(_servers) {
      // Act
      let actual_value = ask(app_port, Get, "/forecasts/atlantis")

      // Assert
      actual_value
      |> should
      |> be_equal(#(404, "{\"error\":\"No forecast for atlantis\"}"))
      |> or_fail_with("GET /forecasts/atlantis should answer 404")
    }),
    it("answers 502 when the service fails", fn(_servers) {
      // Act
      let actual_value = ask(app_port, Get, "/forecasts/broken")

      // Assert
      actual_value
      |> should
      |> be_equal(#(
        502,
        "{\"error\":\"The forecast service failed: HTTP 500\"}",
      ))
      |> or_fail_with("GET /forecasts/broken should answer 502")
    }),
    it(
      "answers 502 when the service answers JSON of another shape",
      fn(_servers) {
        // Act
        let actual_value = ask(app_port, Get, "/forecasts/lima")

        // Assert
        actual_value
        |> should
        |> be_equal(#(
          502,
          "{\"error\":\"The forecast service failed: Expected Int at high, found String\"}",
        ))
        |> or_fail_with("GET /forecasts/lima should answer 502")
      },
    ),
    it("answers 504 when the service does not answer in time", fn(_servers) {
      // Act
      let actual_value = ask(app_port, Get, "/forecasts/slow")

      // Assert
      actual_value
      |> should
      |> be_equal(#(
        504,
        "{\"error\":\"The forecast service did not answer in 300 ms\"}",
      ))
      |> or_fail_with("GET /forecasts/slow should answer 504")
    }),
    it("sends JSON to the service and answers 201", fn(_servers) {
      // Act
      let actual_value = ask(app_port, Post, "/forecasts/oslo/watches")

      // Assert
      actual_value
      |> should
      |> be_equal(#(201, "{\"watch\":\"watch-oslo\"}"))
      |> or_fail_with("POST /forecasts/oslo/watches should answer 201")
    }),
    it("streams the hourly forecast of the service", fn(_servers) {
      // Act
      let actual_value = ask(app_port, Get, "/forecasts/oslo/hourly")

      // Assert
      actual_value
      |> should
      |> be_equal(#(200, "06:00 3C\n07:00 4C\n08:00 5C\n"))
      |> or_fail_with("GET /forecasts/oslo/hourly should stream 3 lines")
    }),
    it("answers 404 before the stream for an unknown city", fn(_servers) {
      // Act
      let actual_value = ask(app_port, Get, "/forecasts/atlantis/hourly")

      // Assert
      actual_value
      |> should
      |> be_equal(#(404, "{\"error\":\"No forecast for atlantis\"}"))
      |> or_fail_with("GET /forecasts/atlantis/hourly should answer 404")
    }),
    it("shows the answers of the guide", fn(_servers) {
      // Arrange
      use expected <- try(
        read("test/outputs/answers.txt")
        |> map_error(describe_error),
      )
      // Act
      let actual_value = guide_answers()

      // Assert
      actual_value
      |> should
      |> be_equal(expected)
      |> or_fail_with("the answers should match test/outputs/answers.txt")
    }),
  ])
}

/// The tests of the client module alone, with no app in front of it.
pub fn client_tests() -> TestSuite {
  unit.describe("get_forecast", [
    unit.it("fails with ServiceFailed when nothing listens", fn() {
      // Act
      let actual_value =
        base_request(Http, "localhost", 19_889)
        |> get_forecast("oslo")

      // Assert
      actual_value
      |> should
      |> be_equal(Error(ServiceFailed("Connection failed: Connection refused")))
      |> or_fail_with("a call to a closed port should fail")
    }),
  ])
}

/// A slow call to the service holds up only its own request.
pub fn slow_service_tests() -> TestSuite {
  unit.describe("A slow forecast service", [
    unit.it("does not hold up the requests of other clients", fn() {
      // Act
      use answers <- try(answer_while_slow())
      // Assert
      answers
      |> should
      |> be_equal(#("fast: 200", "slow: 200"))
      |> or_fail_with("the fast request should answer first")
    }),
  ])
}

/// Starts the app on `port`, with `app_services`.
pub fn start_app(
  port: Int,
  app_services: Services,
) -> Result(ServerHandle, String) {
  server()
  |> context(EmptyContext)
  |> services(app_services)
  |> router(create_router())
  |> start_with_handle(port)
  |> map_error(inspect)
}

/// Sends `method path` to the app on `port`, and gives the status and
/// the body.
pub fn ask(port: Int, method: Method, path: String) -> #(Int, String) {
  let answer =
    new()
    |> client.method(method)
    |> scheme(Http)
    |> host("localhost")
    |> client.port(port)
    |> client.path(path)
    |> client.send()
  get_forecast_result(answer)
}

fn answer_while_slow() -> Result(#(String, String), String) {
  let slow_requests = new_subject()
  use service <- try(start(19_882, slow_requests))
  let answers =
    run_with_app(19_883, test_services(19_882), fn() {
      ask_while_slow(19_883, slow_requests)
    })
  stop(service)
  answers
}

// Sends a request for the slow city, and waits until it reaches the
// service. While the service holds it, a request for another city must
// get its answer. Then the test lets the slow request go.
fn ask_while_slow(
  port: Int,
  slow_requests: Subject(Subject(Nil)),
) -> Result(#(String, String), String) {
  let finished = new_subject()
  spawn(fn() {
    process.send(finished, status_text(ask(port, Get, "/forecasts/slow")))
  })
  use release <- try(
    receive(slow_requests, 2000)
    |> replace_error("The slow request did not reach the service"),
  )
  let fast = status_text(ask(port, Get, "/forecasts/oslo"))
  process.send(release, Nil)
  use slow <- try(
    receive(finished, 2000)
    |> replace_error("The slow request did not finish"),
  )
  Ok(#("fast: " <> fast, "slow: " <> slow))
}

fn status_text(answer: #(Int, String)) -> String {
  to_string(answer.0)
}

fn start_servers() -> Result(Servers, String) {
  use service <- try(start(service_port, new_subject()))
  case start_app(app_port, test_services(service_port)) {
    Ok(app) -> Ok(Servers(service:, app:))
    Error(reason) -> {
      stop(service)
      Error(reason)
    }
  }
}

fn stop_servers(servers: Servers) -> Result(Nil, String) {
  stop(servers.app)
  stop(servers.service)
  Ok(Nil)
}

fn run_with_app(
  port: Int,
  app_services: Services,
  run: fn() -> Result(a, String),
) -> Result(a, String) {
  use app <- try(start_app(port, app_services))
  let answer = run()
  stop(app)
  answer
}

fn body_text(response: HttpResponse) -> String {
  case client.body_text(response) {
    Ok(text) -> text
    Error(Nil) -> "(the body is not UTF-8 text)"
  }
}

// The requests of the guide, each with the answer of the app: the
// request line, the status line, then the body.
fn guide_answers() -> String {
  [
    #(Get, "/forecasts/oslo"),
    #(Get, "/forecasts/atlantis"),
    #(Get, "/forecasts/broken"),
    #(Get, "/forecasts/lima"),
    #(Get, "/forecasts/slow"),
    #(Post, "/forecasts/oslo/watches"),
    #(Get, "/forecasts/oslo/hourly"),
    #(Get, "/forecasts/atlantis/hourly"),
  ]
  |> map(fn(request) {
    let #(status, body) = ask(app_port, request.0, request.1)
    method_to_string(request.0)
    <> " "
    <> request.1
    <> "\n"
    <> to_string(status)
    <> " "
    <> trim_end(body)
    <> "\n"
  })
  |> join("\n")
}

fn get_forecast_result(
  answer: Result(HttpResponse, SendError),
) -> #(Int, String) {
  case answer {
    Ok(response) -> #(response.status, body_text(response))
    Error(ResponseError(response:)) -> #(response.status, body_text(response))
    Error(RequestError(error:)) -> #(0, transport_error_to_string(error))
  }
}
