//// API design rule 1: the value that a function acts on is its first
//// argument.
//// The functions and types below the example stand in for a real package,
//// so the test needs no database and no network.

pub fn save(order: Order, connection: Connection) -> Result(Order, Nil) {
  order |> save_order(connection)
}

pub type Order {
  Order(id: Int)
}

pub type Connection {
  Connection
}

pub fn save_order(order: Order, _connection: Connection) -> Result(Order, Nil) {
  Ok(order)
}
