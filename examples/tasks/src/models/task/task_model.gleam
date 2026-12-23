//// Task model - data access layer

import dream/http/error.{type Error, InternalServerError, NotFound}
import dream_errors.{get_kind_name}
import dream_postgres/pool.{type Connection}
import gleam/float.{truncate}
import gleam/int.{parse, to_string}
import gleam/io.{println, println_error}
import gleam/list
import gleam/option.{type Option, None, Some, map, unwrap}
import gleam/string.{length, split}
import gleam/time/calendar.{
  type Date, type Month, April, August, Date, December, February, January, July,
  June, March, May, November, October, September,
}
import gleam/time/timestamp.{type Timestamp, to_unix_seconds}
import models/task/sql.{
  type CreateTaskRow, type GetTaskRow, type ListByProjectRow, type ListTasksRow,
  type ToggleCompletedRow, type UpdatePositionRow, type UpdateTaskRow,
  create_task, delete_task, find_tasks, get_task, set_task,
}
import types/task.{type Task, type TaskData, Task}

/// Get a single task by ID
///
/// ```gleam
/// import models/task/task_model.{get}
///
/// pub fn load_example(database) {
///   get(7, database)
/// }
/// ```
pub fn get(task_id: Int, database: Connection) -> Result(Task, Error) {
  case get_task(task_id, database) {
    Ok(row) -> Ok(row_to_task(row))
    Error(dream_errors.NotFound(..)) -> Error(NotFound("Task not found"))
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// List all tasks
///
/// ```gleam
/// import models/task/task_model.{list}
///
/// pub fn load_example(database) {
///   list(database)
/// }
/// ```
pub fn list(database: Connection) -> Result(List(Task), Error) {
  println("Model: Executing list_tasks query...")
  case find_tasks(database) {
    Ok(rows) -> {
      println("Model: Got " <> to_string(list.length(rows)) <> " tasks from DB")
      Ok(list.map(rows, list_row_to_task))
    }
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// List tasks by project
///
/// ```gleam
/// import models/task/task_model.{find_by_project}
///
/// pub fn load_example(database) {
///   find_by_project(3, database)
/// }
/// ```
pub fn find_by_project(
  project_id: Int,
  database: Connection,
) -> Result(List(Task), Error) {
  case sql.find_by_project(project_id, database) {
    Ok(rows) -> Ok(list.map(rows, list_by_project_row_to_task))
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// Create a new task
///
/// ```gleam
/// import models/task/task_model.{create}
///
/// pub fn preview(data, database) {
///   create(data, database)
/// }
/// ```
pub fn create(data: TaskData, database: Connection) -> Result(Task, Error) {
  let description = unwrap(data.description, "")
  let default_date = Date(year: 2025, month: January, day: 1)
  let due_date = get_task_due_date(data, default_date)
  let project_id = unwrap(data.project_id, 0)

  case
    create_task(
      data.title,
      Some(description),
      data.completed,
      data.priority,
      Some(due_date),
      data.position,
      project_id,
      database,
    )
  {
    Ok(row) -> Ok(create_row_to_task(row))
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// Update a task
///
/// ```gleam
/// import models/task/task_model.{update}
///
/// pub fn change_example(data, database) {
///   update(7, data, database)
/// }
/// ```
pub fn update(
  task_id: Int,
  data: TaskData,
  database: Connection,
) -> Result(Task, Error) {
  let description = unwrap(data.description, "")
  let default_date = Date(year: 2025, month: January, day: 1)
  let due_date = case data.due_date {
    Some(date_str) -> {
      get_due_date(date_str, default_date)
    }
    None -> default_date
  }
  let project_id = unwrap(data.project_id, 0)

  set_task_data(task_id, data, description, due_date, project_id, database)
}

/// Delete a task
///
/// ```gleam
/// import models/task/task_model.{delete}
///
/// pub fn change_example(database) {
///   delete(7, database)
/// }
/// ```
pub fn delete(task_id: Int, database: Connection) -> Result(Nil, Error) {
  // Check if task exists first
  case get(task_id, database) {
    Ok(_) -> {
      delete_task_record(task_id, database)
    }
    Error(failure) -> Error(failure)
  }
}

/// Toggle the completed status of a task
///
/// ```gleam
/// import models/task/task_model.{set_completed}
///
/// pub fn change_example(database) {
///   set_completed(7, database)
/// }
/// ```
pub fn set_completed(
  task_id: Int,
  database: Connection,
) -> Result(Task, Error) {
  case sql.set_completed(task_id, database) {
    Ok(row) -> Ok(toggle_row_to_task(row))
    Error(dream_errors.NotFound(..)) -> Error(NotFound("Task not found"))
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// Update the position of a task
///
/// ```gleam
/// import models/task/task_model.{set_position}
///
/// pub fn change_example(database) {
///   set_position(7, 1, database)
/// }
/// ```
pub fn set_position(
  task_id: Int,
  position: Int,
  database: Connection,
) -> Result(Task, Error) {
  case sql.set_position(task_id, position, database) {
    Ok(row) -> Ok(update_position_row_to_task(row))
    Error(dream_errors.NotFound(..)) -> Error(NotFound("Task not found"))
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// Update a single field (for auto-save)
///
/// ```gleam
/// import models/task/task_model.{set_field}
///
/// pub fn change_example(database) {
///   set_field(7, "title", "Next step", database)
/// }
/// ```
pub fn set_field(
  task_id: Int,
  field: String,
  value: String,
  database: Connection,
) -> Result(Task, Error) {
  case get(task_id, database) {
    Ok(task) -> {
      let updated_data = create_updated_task_data(field, task, value)
      update(task_id, updated_data, database)
    }
    Error(e) -> Error(e)
  }
}

// Convert a row of the generated module to the domain type
fn row_to_task(row: GetTaskRow) -> Task {
  Task(
    id: row.id,
    title: row.title,
    description: row.description,
    completed: row.completed,
    priority: row.priority,
    due_date: map(row.due_date, calendar_date_to_string),
    position: row.position,
    project_id: row.project_id,
    created_at: timestamp_to_string(row.created_at),
    updated_at: timestamp_to_string(row.updated_at),
  )
}

fn list_row_to_task(row: ListTasksRow) -> Task {
  Task(
    id: row.id,
    title: row.title,
    description: row.description,
    completed: row.completed,
    priority: row.priority,
    due_date: map(row.due_date, calendar_date_to_string),
    position: row.position,
    project_id: row.project_id,
    created_at: timestamp_to_string(row.created_at),
    updated_at: timestamp_to_string(row.updated_at),
  )
}

fn list_by_project_row_to_task(row: ListByProjectRow) -> Task {
  Task(
    id: row.id,
    title: row.title,
    description: row.description,
    completed: row.completed,
    priority: row.priority,
    due_date: map(row.due_date, calendar_date_to_string),
    position: row.position,
    project_id: row.project_id,
    created_at: timestamp_to_string(row.created_at),
    updated_at: timestamp_to_string(row.updated_at),
  )
}

fn create_row_to_task(row: CreateTaskRow) -> Task {
  Task(
    id: row.id,
    title: row.title,
    description: row.description,
    completed: row.completed,
    priority: row.priority,
    due_date: map(row.due_date, calendar_date_to_string),
    position: row.position,
    project_id: row.project_id,
    created_at: timestamp_to_string(row.created_at),
    updated_at: timestamp_to_string(row.updated_at),
  )
}

fn update_row_to_task(row: UpdateTaskRow) -> Task {
  Task(
    id: row.id,
    title: row.title,
    description: row.description,
    completed: row.completed,
    priority: row.priority,
    due_date: map(row.due_date, calendar_date_to_string),
    position: row.position,
    project_id: row.project_id,
    created_at: timestamp_to_string(row.created_at),
    updated_at: timestamp_to_string(row.updated_at),
  )
}

fn toggle_row_to_task(row: ToggleCompletedRow) -> Task {
  Task(
    id: row.id,
    title: row.title,
    description: row.description,
    completed: row.completed,
    priority: row.priority,
    due_date: map(row.due_date, calendar_date_to_string),
    position: row.position,
    project_id: row.project_id,
    created_at: timestamp_to_string(row.created_at),
    updated_at: timestamp_to_string(row.updated_at),
  )
}

fn update_position_row_to_task(row: UpdatePositionRow) -> Task {
  Task(
    id: row.id,
    title: row.title,
    description: row.description,
    completed: row.completed,
    priority: row.priority,
    due_date: map(row.due_date, calendar_date_to_string),
    position: row.position,
    project_id: row.project_id,
    created_at: timestamp_to_string(row.created_at),
    updated_at: timestamp_to_string(row.updated_at),
  )
}

fn timestamp_to_string(ts: Timestamp) -> String {
  let unix_float = to_unix_seconds(ts)
  let unix_int = truncate(unix_float)
  to_string(unix_int)
}

fn calendar_date_to_string(date: Date) -> String {
  let Date(year: y, month: m, day: d) = date
  let month_int = month_to_int(m)
  to_string(y)
  <> "-"
  <> format_two_digits(to_string(month_int))
  <> "-"
  <> format_two_digits(to_string(d))
}

fn month_to_int(month: Month) -> Int {
  case month {
    January -> 1
    February -> 2
    March -> 3
    April -> 4
    May -> 5
    June -> 6
    July -> 7
    August -> 8
    September -> 9
    October -> 10
    November -> 11
    December -> 12
  }
}

fn format_two_digits(s: String) -> String {
  case length(s) {
    1 -> "0" <> s
    _ -> s
  }
}

/// Parse date string (YYYY-MM-DD) into calendar.Date
/// Returns None if parsing fails
fn parse_date_string(date_str: String) -> Option(Date) {
  case split(date_str, "-") {
    [year_str, month_str, day_str] -> {
      parse_date_parts(year_str, month_str, day_str)
    }
    _ -> None
  }
}

fn int_to_month(month_int: Int) -> Option(Month) {
  case month_int {
    1 -> Some(January)
    2 -> Some(February)
    3 -> Some(March)
    4 -> Some(April)
    5 -> Some(May)
    6 -> Some(June)
    7 -> Some(July)
    8 -> Some(August)
    9 -> Some(September)
    10 -> Some(October)
    11 -> Some(November)
    12 -> Some(December)
    _ -> None
  }
}

fn get_due_date(date_str, default_date) {
  case parse_date_string(date_str) {
    Some(parsed_date) -> parsed_date
    None -> default_date
  }
}

fn set_task_data(
  task_id: Int,
  data: TaskData,
  description,
  due_date,
  project_id,
  database: Connection,
) {
  case
    set_task(
      task_id,
      data.title,
      Some(description),
      data.completed,
      data.priority,
      Some(due_date),
      project_id,
      database,
    )
  {
    Ok(row) -> Ok(update_row_to_task(row))
    Error(dream_errors.NotFound(..)) -> Error(NotFound("Task not found"))
    Error(reason) -> Error(handle_database_error(reason))
  }
}

fn delete_task_record(task_id: Int, database: Connection) {
  case delete_task(task_id, database) {
    Ok(_) -> Ok(Nil)
    Error(reason) -> Error(handle_database_error(reason))
  }
}

fn get_description(value: String) {
  case value {
    "" -> None
    _ -> Some(value)
  }
}

fn get_due_date_field(value: String) {
  case value {
    "" -> None
    _ -> Some(value)
  }
}

fn create_date_from_parts(month_int, year, day) {
  case int_to_month(month_int) {
    Some(month) -> Some(Date(year: year, month: month, day: day))
    None -> None
  }
}

// Log only the category. SQL values and connection details stay private.
fn handle_database_error(reason: dream_errors.Error(cause)) -> Error {
  println_error("Database operation failed. " <> get_kind_name(reason))
  InternalServerError("Database error")
}

fn get_task_due_date(data: TaskData, default_date) {
  case data.due_date {
    Some(date_str) -> {
      get_due_date(date_str, default_date)
    }
    None -> default_date
  }
}

fn create_updated_task_data(field: String, task: Task, value: String) {
  case field {
    "title" ->
      task.TaskData(
        title: value,
        description: task.description,
        completed: task.completed,
        priority: task.priority,
        due_date: task.due_date,
        position: task.position,
        project_id: task.project_id,
      )
    "description" ->
      task.TaskData(
        title: task.title,
        description: get_description(value),
        completed: task.completed,
        priority: task.priority,
        due_date: task.due_date,
        position: task.position,
        project_id: task.project_id,
      )
    "due_date" ->
      task.TaskData(
        title: task.title,
        description: task.description,
        completed: task.completed,
        priority: task.priority,
        due_date: get_due_date_field(value),
        position: task.position,
        project_id: task.project_id,
      )
    _ ->
      task.TaskData(
        title: task.title,
        description: task.description,
        completed: task.completed,
        priority: task.priority,
        due_date: task.due_date,
        position: task.position,
        project_id: task.project_id,
      )
  }
}

fn parse_date_parts(year_str, month_str, day_str) {
  case parse(year_str), parse(month_str), parse(day_str) {
    Ok(year), Ok(month_int), Ok(day) -> {
      create_date_from_parts(month_int, year, day)
    }
    _, _, _ -> None
  }
}
