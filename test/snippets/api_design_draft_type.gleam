//// API design rule 8: a reminder with no time has its own type, so
//// `add_reminder` cannot take one.

pub fn reminder(
  name name: String,
  to topic: Topic(message),
) -> ReminderDraft(message) {
  ReminderDraft(name:, topic:)
}

pub fn daily_at(
  draft: ReminderDraft(message),
  hour hour: Int,
  minute minute: Int,
) -> Reminder(message) {
  Reminder(draft:, hour:, minute:)
}

pub fn add_reminder(config: Config, reminder: Reminder(message)) -> Config {
  Config(reminder_names: [reminder.draft.name, ..config.reminder_names])
}

pub type Topic(message) {
  Topic(name: String)
}

pub type ReminderDraft(message) {
  ReminderDraft(name: String, topic: Topic(message))
}

pub type Reminder(message) {
  Reminder(draft: ReminderDraft(message), hour: Int, minute: Int)
}

pub type Config {
  Config(reminder_names: List(String))
}
