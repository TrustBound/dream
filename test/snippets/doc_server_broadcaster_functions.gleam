//// Doc comment examples: the functions of dream/services/broadcaster

import dream/services/broadcaster.{
  type Broadcaster, type Channel, type CountError, channel_to_selector,
  count_subscribers, publish, start_broadcaster, subscribe, unsubscribe,
}
import gleam/erlang/process.{type Selector}
import gleam/option.{type Option, Some}
import gleam/otp/actor.{type StartError}

pub type ChatEvent {
  UserJoined(String)
}

pub fn start_chat_bus() -> Result(Broadcaster(message), StartError) {
  start_broadcaster()
}

pub fn listen_to(my_broadcaster: Broadcaster(message)) -> Selector(message) {
  let channel = subscribe(my_broadcaster)
  let selector = channel_to_selector(channel)
  selector
}

pub fn announce(my_broadcaster: Broadcaster(ChatEvent)) -> Nil {
  publish(my_broadcaster, UserJoined("Alice"))
}

pub fn leave(
  my_broadcaster: Broadcaster(message),
  channel: Channel(message),
) -> Nil {
  unsubscribe(my_broadcaster, channel)
}

pub fn initial_state(
  my_broadcaster: Broadcaster(message),
) -> #(Int, Option(Selector(message))) {
  let channel = subscribe(my_broadcaster)
  let selector = channel_to_selector(channel)
  #(0, Some(selector))
}

pub fn listener_count(
  my_broadcaster: Broadcaster(message),
) -> Result(Int, CountError) {
  count_subscribers(my_broadcaster)
}
