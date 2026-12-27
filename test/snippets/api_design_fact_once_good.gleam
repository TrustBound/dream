//// API design rule 4: each fact comes once. The person already holds the
//// organization.
//// The functions and types below the example stand in for a real package,
//// so the test needs no database and no network.

pub type Report {
  Report(title: String)
}

pub type Connection {
  Connection
}

pub type Person {
  Person(id: Int, organization: String)
}

pub fn save(report: Report, admin: Person, connection: Connection) {
  report |> save_report(connection, by: admin)
}

pub fn save_report(
  report: Report,
  _connection: Connection,
  by _person: Person,
) -> Result(Report, Nil) {
  Ok(report)
}
