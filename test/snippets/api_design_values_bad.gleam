//// API design rule 9, what not to do: the topic is named as text, so a typo
//// or a handler for the wrong message still compiles.
//// The functions and types below the example stand in for a real package,
//// so the test needs no database and no network.

pub fn subscribe_receipts() -> Nil {
  subscribe(to: "order_paid", handler: send_receipt)
}

pub fn subscribe(
  to _topic: String,
  handler _handler: fn(String) -> Nil,
) -> Nil {
  Nil
}

pub fn send_receipt(_message: String) -> Nil {
  Nil
}
