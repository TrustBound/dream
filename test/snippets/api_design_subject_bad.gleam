//// API design rule 1, what not to do: a `_` steers the subject into second
//// place.
//// The functions and types below the example stand in for a real package,
//// so the test needs no database and no network.

pub fn save(order: Order, connection: Connection) -> Result(Order, Nil) {
  order |> save_order(connection, _)
}

pub type Order {
  Order(id: Int)
}

pub type Connection {
  Connection
}

pub fn save_order(_connection: Connection, order: Order) -> Result(Order, Nil) {
  Ok(order)
}
