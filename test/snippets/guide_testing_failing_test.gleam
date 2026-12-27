//// Testing guide: a test that fails, to show the report of a failure
////
//// The app is test/snippets/guide_getting_started_app.gleam. The test
//// expects 200 from a path that has no route.

import dream/context.{EmptyContext}
import dream/dream.{route_request}
import dream/http/request.{type Request, Get, Http, Http1, Request}
import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/option.{None}
import snippets/guide_getting_started_app.{app_router}

pub fn tests() -> TestSuite {
  describe("hello app", [
    it("answers GET /about with 200", fn() {
      // Arrange
      let request = get("/about")

      // Act
      let response =
        route_request(app_router(), request, EmptyContext, EmptyServices)

      // Assert
      response.status
      |> should
      |> be_equal(200)
      |> or_fail_with("GET /about should answer 200")
    }),
  ])
}

fn get(path: String) -> Request {
  Request(
    method: Get,
    protocol: Http,
    version: Http1,
    path: path,
    query: "",
    params: [],
    host: None,
    port: None,
    remote_address: None,
    body: request.Text(""),
    headers: [],
    cookies: [],
    content_type: None,
    content_length: None,
  )
}
