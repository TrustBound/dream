//// BEAM guide: a call that waits forever, and a call with a timeout

import dream/http/response.{type Response, create_text_response}
import dream/http/status.{not_found, ok, service_unavailable}
import gleam/erlang/process.{type Subject, call, call_forever}
import gleam/int.{to_string}
import snippets/beam_guide_bottleneck.{type PriceMessage, GetPrice}
import snippets/beam_guide_links.{run_in_helper}

/// Wrong: if the price service never answers, the request never ends
pub fn price_or_wait_forever(
  prices: Subject(PriceMessage),
  sku: String,
) -> Response {
  case call_forever(prices, GetPrice(sku, _)) {
    Ok(price) -> create_text_response(ok, to_string(price))
    Error(Nil) -> create_text_response(not_found, "No such product")
  }
}

/// Fix: wait at most `timeout` milliseconds, and answer 503 after that
pub fn price_with_timeout(
  prices: Subject(PriceMessage),
  sku: String,
  timeout: Int,
) -> Response {
  let answer =
    run_in_helper(fn() {
      call(prices, waiting: timeout, sending: GetPrice(sku, _))
    })
  get_price(answer)
}

fn get_price(answer) {
  case answer {
    Ok(Ok(price)) -> create_text_response(ok, to_string(price))
    Ok(Error(Nil)) -> create_text_response(not_found, "No such product")
    Error(Nil) ->
      create_text_response(
        service_unavailable,
        "The price service did not answer in time",
      )
  }
}
