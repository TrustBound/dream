//// Test examples from the testing guide that the guide shows without imports.

import dream_test/matchers.{be_equal, be_ok, be_some, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/types.{type MatchResult, MatchFailed, MatchOk}
import dream_test/unit.{type UnitNode, describe, it}
import gleam/list.{first}
import gleam/string.{uppercase}
import snippets/testing_guide_extract_user_name.{extract_user_name}
import snippets/testing_guide_user.{
  type User, User, create_user, find_user, list_users, validate_email,
  validate_user,
}

pub fn chaining_tests() -> TestSuite {
  describe("chaining matchers", [
    it("finds a user by ID", fn() {
      // Arrange
      let user = User(id: 1, name: "Alice", email: "alice@example.com")

      // Extract from Option then assert

      // Act
      let actual_value = find_user(1)

      // Assert
      actual_value
      |> should()
      // Unwraps Option, passes inner value
      |> be_some()
      // Asserts on the unwrapped value
      |> be_equal(user)
      |> or_fail_with("User should exist")
    }),
    it("accepts a valid email", fn() {
      // Extract from Result then assert

      // Act
      let actual_value = validate_email("test@example.com")

      // Assert
      actual_value
      |> should()
      // Unwraps Result, passes Ok value
      |> be_ok()
      // Asserts on the unwrapped value
      |> be_equal("test@example.com")
      |> or_fail_with("Email should be valid")
    }),
  ])
}

pub fn custom_matcher_tests() -> UnitNode {
  it("reads the name from a valid user", fn() {
    // Arrange
    let json_body =
      "{\"id\": 1, \"name\": \"Alice\", \"email\": \"alice@example.com\"}"

    // Act
    let actual_value = validate_user(json_body)

    // Assert
    actual_value
    |> should()
    |> extract_user_name(fn(user) { user.name })
    |> be_equal("Alice")
    |> or_fail_with("Name should be Alice")
  })
}

pub fn black_box_tests() -> TestSuite {
  describe("finding a user", [
    // ✅ Good - tests observable behavior
    it("finds a user by ID", fn() {
      // Act
      let actual_value = find_user(1)

      // Assert
      actual_value
      |> should()
      |> be_some()
      |> or_fail_with("Should find user")
    }),
    // ❌ Bad - tests internal implementation
    it("stores Alice first in the user list", fn() {
      // Act
      let actual_value =
        list_users()
        |> first()

      // Assert
      actual_value
      |> should()
      |> be_ok()
      |> extract_name()
      |> be_equal("Alice")
      |> or_fail_with("Alice should be first")
    }),
  ])
}

pub fn one_assertion_tests() -> TestSuite {
  // ✅ Good - focused tests
  describe("creating a user", [
    it("accepts a user with a name and an email address", fn() {
      // Act
      let actual_value = create_user("Alice", "alice@example.com")

      // Assert
      actual_value
      |> should()
      |> be_ok()
      |> or_fail_with("Should create user")
    }),
    it("keeps the name of the user", fn() {
      // Act
      let actual_value = create_user("Alice", "alice@example.com")

      // Assert
      actual_value
      |> should()
      |> be_ok()
      |> extract_name()
      |> be_equal("Alice")
      |> or_fail_with("Name should be Alice")
    }),
  ])
}

pub fn created_user_name_test() -> UnitNode {
  it("keeps the new user's name", fn() {
    // Act
    let result = create_user("Alice", "alice@example.com")

    // Assert
    result
    |> should()
    |> be_ok()
    |> extract_name()
    |> be_equal("Alice")
    |> or_fail_with("Name should be Alice")
  })
}

pub fn arrange_act_assert_test() -> UnitNode {
  it("changes every letter to uppercase", fn() {
    // Arrange
    let input = "hello"

    // Act
    let result = uppercase(input)

    // Assert
    result
    |> should()
    |> be_equal("HELLO")
    |> or_fail_with("Should uppercase")
  })
}

/// Extract the name from a user, for chaining.
pub fn extract_name(result: MatchResult(User)) -> MatchResult(String) {
  case result {
    MatchOk(user) -> MatchOk(user.name)
    MatchFailed(failure) -> MatchFailed(failure)
  }
}
