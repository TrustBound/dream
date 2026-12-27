//// Naming: the noun shows how many. `load_orders` gives a list, and
//// `load_order` gives one.

import gleam/list.{filter, find}

pub type Order {
  Order(id: Int, customer_id: Int, total: Int)
}

pub type OrderStore {
  OrderStore(orders: List(Order))
}

pub fn load_orders(store: OrderStore, customer_id: Int) -> List(Order) {
  filter(store.orders, is_order_of(_, customer_id))
}

pub fn load_order(store: OrderStore, id: Int) -> Result(Order, Nil) {
  find(store.orders, has_id(_, id))
}

fn is_order_of(order: Order, customer_id: Int) -> Bool {
  order.customer_id == customer_id
}

fn has_id(order: Order, id: Int) -> Bool {
  order.id == id
}
