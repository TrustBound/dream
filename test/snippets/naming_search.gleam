//// Naming: `find_{noun}` searches a value and gives what matches,
//// `count_{noun}` counts the parts that match, and `compare_{noun}` gives
//// the order of two values.

import gleam/list.{count, filter, find}
import gleam/order.{type Order}
import gleam/string.{compare}

pub type User {
  User(id: Int, name: String, email: String, active: Bool)
}

pub fn find_user_by_email(
  users: List(User),
  email: String,
) -> Result(User, Nil) {
  find(users, has_email(_, email))
}

pub fn find_inactive_users(users: List(User)) -> List(User) {
  filter(users, is_inactive)
}

pub fn count_active_users(users: List(User)) -> Int {
  count(users, is_active)
}

pub fn compare_user_names(first: User, second: User) -> Order {
  compare(first.name, second.name)
}

fn has_email(user: User, email: String) -> Bool {
  user.email == email
}

fn is_active(user: User) -> Bool {
  user.active
}

fn is_inactive(user: User) -> Bool {
  !user.active
}
