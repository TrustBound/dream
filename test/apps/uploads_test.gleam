//// Tests for the snippets of the uploads app, run against its route table.

import dream/dream
import dream/http/request.{Post}
import dream_test/assertions/should.{equal, or_fail_with, should}
import dream_test/unit.{type UnitTest, describe, it}
import fixtures/request as test_request
import matchers/extract_body_text.{extract_body_text}
import snippets/uploads/routes.{my_router}
import snippets/uploads/services.{my_services}

pub fn tests() -> UnitTest {
  describe("uploads", [
    it("max body size example router answers POST /upload", fn() {
      // Arrange
      let request =
        test_request.create_request_with_body(Post, "/upload", "report.csv")

      // Act
      let response =
        dream.route_request(my_router(), request, Nil, my_services())

      // Assert
      response
      |> should()
      |> extract_body_text()
      |> equal("Received report.csv")
      |> or_fail_with("POST /upload should return 'Received report.csv'")
    }),
  ])
}
