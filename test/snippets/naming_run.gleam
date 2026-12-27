//// Naming: `run_{noun}` runs an operation to its end in the call. The
//// functions of dream_postgres and dream_migrate are stood in below, so the
//// test needs no database.

pub type Connection {
  Connection
}

pub type Transaction {
  Transaction(connection: Connection)
}

pub type Settings {
  Settings(folder: String)
}

pub type Database {
  Database(url: String)
}

pub fn run_all(
  plan: Transaction,
  settings: Settings,
  database: Database,
  connection: Connection,
) -> #(Result(Nil, String), Result(Int, String)) {
  let created = run_sql("CREATE TABLE notes (id int)", connection)
  let saved = run_transaction(plan, save_note)
  let Nil = run_command_line(settings, database)
  #(created, saved)
}

pub fn run_sql(_sql: String, _connection: Connection) -> Result(Nil, String) {
  Ok(Nil)
}

pub fn run_transaction(
  plan: Transaction,
  callback: fn(Connection) -> Result(value, String),
) -> Result(value, String) {
  callback(plan.connection)
}

pub fn save_note(_connection: Connection) -> Result(Int, String) {
  Ok(1)
}

pub fn run_command_line(_settings: Settings, _database: Database) -> Nil {
  Nil
}
