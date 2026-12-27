//// API design rule 9: a topic is a value with the type of its message.
//// The functions and types below the example stand in for a real package,
//// so the test needs no database and no network.

pub type Topic(message) {
  Topic(name: String)
}

pub type OrderPaid {
  OrderPaid(order_id: Int)
}

pub fn order_paid() -> Topic(OrderPaid) {
  Topic(name: "order_paid")
}

pub fn subscribe_receipts() -> Nil {
  subscribe(to: order_paid(), handler: send_receipt)
}

pub fn subscribe(
  to _topic: Topic(message),
  handler _handler: fn(message) -> Nil,
) -> Nil {
  Nil
}

pub fn send_receipt(_message: OrderPaid) -> Nil {
  Nil
}
