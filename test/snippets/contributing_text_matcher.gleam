//// Match the text of a response and keep the earlier matcher failure.

import dream/http/response.{type Response, Text}
import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import gleam/option.{Some}

pub fn extract_text(result: MatchResult(Response)) -> MatchResult(String) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(response) -> {
      get_response_text(response)
    }
  }
}

fn non_text_body_failure() -> MatchResult(String) {
  MatchFailed(AssertionFailure(
    operator: "extract_text",
    message: "Expected Text body",
    payload: Some(CustomMatcherFailure(
      actual: "Non-text body type",
      description: "Body is not Text",
    )),
  ))
}

fn get_response_text(response: Response) -> MatchResult(String) {
  case response.body {
    Text(text) -> MatchOk(text)
    _non_text_body -> non_text_body_failure()
  }
}
