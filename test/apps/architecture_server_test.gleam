//// Tests for the snippets of the architecture_server app, run against its route table.

import dream/dream
import dream/http/request.{Get}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import gleam/option.{None}
import matchers/extract_body_text.{extract_body_text}
import snippets/architecture_server
import snippets/architecture_server/context.{MyContext, User}
import snippets/architecture_server/routes.{create_router}
import snippets/architecture_server/services.{
  Database, Services, initialize_services,
}

pub fn tests() -> UnitTest {
  describe("architecture_server", [
    it("initialize_services holds one user", fn() {
      // Arrange
      let expected =
        Services(
          database: Database(users: [
            User(name: "Ada"),
          ]),
        )

      // Act
      let services = initialize_services()

      // Assert
      services
      |> should()
      |> equal(expected)
      |> or_fail_with("initialize_services should hold Ada")
    }),
    it("create_custom_server uses MyContext", fn() {
      // Arrange
      let server = architecture_server.create_custom_server()

      // Act
      let context = dream.get_context(server)

      // Assert
      context
      |> should()
      |> equal(MyContext(request_id: "", user: None))
      |> or_fail_with("custom server should use MyContext")
    }),
    it("create_custom_server holds the services", fn() {
      // Arrange
      let server = architecture_server.create_custom_server()

      // Act
      let services = dream.get_services(server)

      // Assert
      services
      |> should()
      |> equal(initialize_services())
      |> or_fail_with("custom server should hold initialize_services()")
    }),
    it("create_router answers GET / with Home", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")

      // Act
      let response = dream.route_request(create_router(), request, Nil, Nil)

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Home")
      |> or_fail_with("GET / should return Home")
    }),
  ])
}
