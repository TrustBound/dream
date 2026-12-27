//// Naming: `print_{noun}` writes text to standard output or standard
//// error, and `sort_{noun}` gives the same items in another order.

import gleam/int.{to_string}
import gleam/io.{println, println_error}
import gleam/list.{sort}
import gleam/order.{type Order}
import gleam/string.{compare}

pub type User {
  User(id: Int, name: String)
}

pub fn print_startup_message(port: Int) -> Nil {
  println(format_startup_message(port))
}

pub fn print_config_error(message: String) -> Nil {
  println_error("The config is not valid: " <> message)
}

pub fn sort_users_by_name(users: List(User)) -> List(User) {
  sort(users, compare_user_names)
}

pub fn format_startup_message(port: Int) -> String {
  "Listening on port " <> to_string(port)
}

fn compare_user_names(first: User, second: User) -> Order {
  compare(first.name, second.name)
}
