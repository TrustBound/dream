//// Doc comment example: dream/servers/mist/server.services, the services.

pub type Services {
  Services(database: Connection, cache: Cache)
}

pub fn initialize_services() -> Services {
  let database = connect_to_database()
  let cache = create_cache()
  Services(database: database, cache: cache)
}

pub type Connection {
  Connection(url: String)
}

pub type Cache {
  Cache(entries: List(#(String, String)))
}

fn connect_to_database() -> Connection {
  Connection(url: "postgres://localhost/app")
}

fn create_cache() -> Cache {
  Cache(entries: [])
}
