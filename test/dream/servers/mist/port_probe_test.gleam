//// Check startup decisions without reserving a fixed port.

import dream/servers/mist/port_probe.{is_in_use}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/option.{None, Some}

pub fn tests() -> TestSuite {
  describe("port probe", [
    it("accepts an unused local port", fn() {
      // Arrange
      let port = free_port()

      // Act
      let actual = is_in_use(None, port)

      // Assert
      actual
      |> should()
      |> be_equal(False)
      |> or_fail_with("The released port should be available")
    }),
    it("does not interpret an invalid address as a listener", fn() {
      // Arrange
      let address = Some("not an IPv4 address")

      // Act
      let actual = is_in_use(address, 80)

      // Assert
      actual
      |> should()
      |> be_equal(False)
      |> or_fail_with("A malformed address cannot identify a listener")
    }),
  ])
}

@external(erlang, "port_ffi", "free_port")
fn free_port() -> Int
