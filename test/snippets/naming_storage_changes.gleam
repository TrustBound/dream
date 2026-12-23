//// Naming: `delete_{noun}` removes from storage, and `copy_{noun}` copies
//// from storage to storage.

import gleam/dict
import simplifile.{type FileError, copy_file}
import snippets/naming_state.{type Database, Database}

pub fn delete_user(database: Database, id: Int) -> Database {
  Database(users: dict.delete(database.users, id))
}

pub fn delete_upload(path: String) -> Result(Nil, FileError) {
  simplifile.delete(path)
}

pub fn copy_upload_to_archive(
  path: String,
  archive_path: String,
) -> Result(Nil, FileError) {
  copy_file(at: path, to: archive_path)
}
