//// Example for the doc comment of `params.require_json`.

import dream/http/error.{type Error}
import dream/http/params.{require_json}
import dream/http/request.{type Request}
import gleam/dynamic/decode.{type Decoder, field, int, string, success}
import gleam/result.{try}

pub type NewTask {
  NewTask(title: String, priority: Int)
}

pub fn read_task(request: Request) -> Result(NewTask, Error) {
  use task <- try(require_json(request, new_task_decoder()))
  Ok(task)
}

fn new_task_decoder() -> Decoder(NewTask) {
  use title <- field("title", string)
  use priority <- field("priority", int)
  success(NewTask(title: title, priority: priority))
}
