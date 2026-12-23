//// API design rule 17: the app owns its data. The package reads it through
//// a named function that the app gives it.
//// The functions and types below the example stand in for a real package,
//// so the test needs no database and no network.

pub type Connection {
  Connection
}

pub type ShopError {
  ShopError(reason: String)
}

pub type Error(cause) {
  Failed(cause: cause)
}

pub type Topic {
  Topic(name: String)
}

pub type Audience {
  Audience(organization_ids: List(String))
}

pub type Reminder {
  Reminder(name: String, topic: Topic, audience: Audience)
}

pub fn load_organizations(
  connection: Connection,
) -> Result(List(String), Error(ShopError)) {
  load_active_organization_ids(connection)
}

pub fn digest_reminder(connection: Connection) -> Reminder {
  reminder(
    name: "digest",
    to: digest_due(),
    for: every_organization(load_organizations, connection),
  )
}

pub fn load_active_organization_ids(
  _connection: Connection,
) -> Result(List(String), Error(ShopError)) {
  Ok(["acme", "globex"])
}

pub fn digest_due() -> Topic {
  Topic(name: "digest_due")
}

pub fn every_organization(
  load: fn(Connection) -> Result(List(String), Error(ShopError)),
  connection: Connection,
) -> Audience {
  case load(connection) {
    Ok(ids) -> Audience(organization_ids: ids)
    Error(Failed(ShopError(_))) -> Audience(organization_ids: [])
  }
}

pub fn reminder(
  name name: String,
  to topic: Topic,
  for audience: Audience,
) -> Reminder {
  Reminder(name:, topic:, audience:)
}
