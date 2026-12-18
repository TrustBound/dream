//// Design principles: a capture is allowed when it is passed straight on.
//// `discount_orders` passes the capture to `map`. `create_discount` is the
//// counterexample: it returns the capture, which then hides the percent.

import gleam/list.{map}

pub type Order {
  Order(total: Int)
}

pub fn discount_order(order: Order, percent: Int) -> Order {
  Order(total: order.total - order.total * percent / 100)
}

pub fn discount_orders(orders: List(Order), percent: Int) -> List(Order) {
  map(orders, discount_order(_, percent))
}

pub fn create_discount(percent: Int) -> fn(Order) -> Order {
  discount_order(_, percent)
}
