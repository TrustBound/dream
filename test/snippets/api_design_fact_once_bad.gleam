//// API design rule 4, what not to do: the organization comes twice, once as
//// an argument and once inside the person.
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
  report |> save_report(connection, organization: "acme", by: admin)
}

pub fn save_report(
  report: Report,
  _connection: Connection,
  organization _organization: String,
  by _person: Person,
) -> Result(Report, Nil) {
  Ok(report)
}
