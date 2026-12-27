import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{before_each, describe, it}
import gleam/result.{try}
import simplifile.{
  type FileError, create_directory_all, delete_all, describe_error, read, write,
}

const test_directory = "tmp/testing_guide_integration"

pub fn tests() -> TestSuite {
  describe("saving users", [
    before_each(fn() {
      // Delete files from earlier runs
      case delete_all([test_directory]) {
        Ok(_) -> Ok(Nil)
        Error(reason) ->
          Error("Could not delete test files. " <> describe_error(reason))
      }
    }),
    it("keeps a user after the request ends", fn() {
      // Uses the real file system

      // Act
      let actual_value = save_user(test_directory, "alice", "Alice")

      // Assert
      actual_value
      |> should()
      |> be_equal(Ok("Alice"))
      |> or_fail_with("Should read back the saved user")
    }),
  ])
}

pub fn save_user(
  directory: String,
  id: String,
  name: String,
) -> Result(String, FileError) {
  let path = directory <> "/" <> id <> ".txt"
  use _ <- try(create_directory_all(directory))
  use _ <- try(write(to: path, contents: name))
  read(path)
}
