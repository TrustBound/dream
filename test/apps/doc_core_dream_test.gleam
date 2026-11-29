//// Tests for the snippets of the doc_core_dream app, run against its route table.

import dream/http/request.{Get}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import gleam/option.{None}
import matchers/extract_body_text.{extract_body_text}
import snippets/doc_core_dream
import snippets/doc_core_dream/context.{MyContext}
import snippets/doc_core_dream/routes.{my_router}
import snippets/doc_core_dream/services.{my_services}
import snippets/doc_core_dream_get_context
import snippets/doc_core_dream_get_router
import snippets/doc_core_dream_get_services

pub fn tests() -> UnitTest {
  describe("doc_core_dream", [
    it("get_router example returns the router", fn() {
      // Arrange
      let expected = my_router()

      // Act
      let configured_router = doc_core_dream_get_router.configured_router()

      // Assert
      configured_router
      |> should()
      |> equal(expected)
      |> or_fail_with("configured_router should return my_router()")
    }),
    it("get_context example returns the context", fn() {
      // Arrange
      let expected = MyContext(user: None)

      // Act
      let context = doc_core_dream_get_context.configured_context()

      // Assert
      context
      |> should()
      |> equal(expected)
      |> or_fail_with("configured_context should be MyContext(user: None)")
    }),
    it("get_services example returns the services", fn() {
      // Arrange
      let expected = my_services()

      // Act
      let services = doc_core_dream_get_services.configured_services()

      // Assert
      services
      |> should()
      |> equal(expected)
      |> or_fail_with("configured_services should return my_services()")
    }),
    it("route_request example routes GET / to the home controller", fn() {
      // Arrange
      let request = test_request.create_request(Get, "/")

      // Act
      let response =
        doc_core_dream.handle(my_router(), request, Nil, my_services())

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Home")
      |> or_fail_with("handle should return the body Home")
    }),
  ])
}
