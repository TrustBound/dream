//// The lists suite of the guide "Test a Dream app's database code with
//// recorded queries". The tests share one database, so the run gives
//// this suite `max_concurrency: 1`.

import app_request.{body_text, send}
import dream/http/request.{type Method, Get, Post}
import dream/http/response.{type Response}
import dream_test/context.{setup}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit_context.{describe, it}
import gleam/int.{to_string}
import gleam/result.{map, map_error, try}
import gleam/string.{contains, inspect, repeat, starts_with}
import lists/list_model.{create}
import lists/router.{create_router}
import recorded_queries/database_setup.{
  type App, recorder_mode, start_app, stop_app,
}

pub fn tests() -> TestSuite {
  describe("Lists", setup(start_lists_app, teardown: stop_app), [
    it("creates a list with its items", fn(app: App) {
      // Arrange
      let response =
        request(
          app,
          Post,
          "/lists",
          "{\"name\":\"Groceries\",\"items\":[\"Milk\",\"Eggs\"]}",
        )

      // Act
      let actual_value = #(response.status, body_text(response))

      // Assert
      actual_value
      |> should
      |> be_equal(#(
        201,
        "{\"id\":1,\"name\":\"Groceries\",\"items\":[\"Milk\",\"Eggs\"]}",
      ))
      |> or_fail_with("POST /lists should create Groceries")
    }),
    it("shows a list with its items", fn(app: App) {
      // Arrange
      use hardware <- try(add_list(app, "Hardware", ["Nails", "Glue"]))
      let response = request(app, Get, "/lists/" <> hardware, "")
      // Act
      let actual_value = body_text(response)

      // Assert
      actual_value
      |> should
      |> be_equal(
        "{\"id\":"
        <> hardware
        <> ",\"name\":\"Hardware\",\"items\":[\"Nails\",\"Glue\"]}",
      )
      |> or_fail_with("GET /lists/:id should show Hardware")
    }),
    it("keeps no list when an item is too long", fn(app: App) {
      // Arrange
      let response =
        request(
          app,
          Post,
          "/lists",
          "{\"name\":\"Party\",\"items\":[\"Cake\",\""
            <> repeat("Balloons ", 5)
            <> "\"]}",
        )
      let lists = body_text(request(app, Get, "/lists", ""))

      // Act
      let actual_value = #(response.status, contains(lists, "Party"))

      // Assert
      actual_value
      |> should
      |> be_equal(#(422, False))
      |> or_fail_with("the transaction should roll back, and keep no Party")
    }),
    it("shares a list with a link", fn(app: App) {
      // Arrange
      use camping <- try(add_list(app, "Camping", ["Tent"]))
      // Playback gives "[hidden]": the recorder never wrote the token
      // Act
      let actual_value =
        body_text(request(app, Get, "/lists/" <> camping <> "/share", ""))
        |> starts_with("{\"url\":\"/shared/")

      // Assert
      actual_value
      |> should
      |> be_equal(True)
      |> or_fail_with("GET /lists/:id/share should give a link")
    }),
    it("answers 404 for a list that does not exist", fn(app: App) {
      // Arrange
      let response = request(app, Get, "/lists/999", "")

      // Act
      let actual_value = #(response.status, body_text(response))

      // Assert
      actual_value
      |> should
      |> be_equal(#(404, "{\"error\":\"No list 999\"}"))
      |> or_fail_with("GET /lists/999 should answer 404")
    }),
  ])
}

fn start_lists_app() -> Result(App, String) {
  use mode <- try(recorder_mode())
  start_app(mode, "lists")
}

fn request(app: App, method: Method, path: String, body: String) -> Response {
  send(create_router(), app.services, method, path, body)
}

// Makes a list with the model, and gives its id as text for a path
fn add_list(
  app: App,
  name: String,
  items: List(String),
) -> Result(String, String) {
  create(name, items, app.services.database)
  |> map(fn(created) { to_string(created.id) })
  |> map_error(inspect)
}
