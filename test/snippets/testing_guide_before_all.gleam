import dream/dream.{route_request}
import dream/http/request.{Get}
import dream/http/response.{create_text_response}
import dream/http/status.{ok}
import dream/router.{type Router, route, router}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{after_all, before_all, describe, it}
import fixtures/request.{create_request} as _

pub fn tests() -> TestSuite {
  describe("a running server", [
    before_all(fn() {
      // Start shared resources once, such as a server
      Ok(Nil)
    }),
    after_all(fn() {
      // Stop them
      Ok(Nil)
    }),
    it("shows the home page", fn() {
      // Arrange
      let request = create_request(Get, "/")

      // Act
      let actual_value = route_request(app_router(), request, Nil, Nil).status

      // Assert
      actual_value
      |> should()
      |> be_equal(200)
      |> or_fail_with("Should return 200")
    }),
    it("shows the list of users", fn() {
      // Arrange
      let request = create_request(Get, "/users")

      // Act
      let actual_value = route_request(app_router(), request, Nil, Nil).status

      // Assert
      actual_value
      |> should()
      |> be_equal(200)
      |> or_fail_with("Should return 200")
    }),
  ])
}

pub fn app_router() -> Router(Nil, Nil) {
  router()
  |> route(method: Get, path: "/", controller: show_home, middleware: [])
  |> route(method: Get, path: "/users", controller: list_users, middleware: [])
}

fn show_home(_request, _context, _services) {
  create_text_response(ok, "Home")
}

fn list_users(_request, _context, _services) {
  create_text_response(ok, "Users")
}
