//// The contract of the headlines feed: the same test runs against the
//// fake, and against the real service when `NEWS_HEADLINES_URL` is set.

import dream_http_client/client.{type ClientRequest}
import dream_mock_server/server.{type ServerHandle, start_with_config, stop}
import dream_test/context.{setup}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/types.{type AssertionResult}
import dream_test/unit_context.{type ContextNode, describe, it, skip}
import envoy.{get}
import fake_news_service.{feed, news_routes}
import gleam/http.{type Scheme, Http, Https}
import gleam/list.{length}
import gleam/option.{Some, to_result, unwrap}
import gleam/result.{map, map_error, replace_error, try}
import gleam/string.{inspect}
import gleam/uri.{type Uri, parse}
import news_service.{feed_request, get_headlines}

/// The port of the fake in this suite.
pub const contract_port = 19_913

pub fn tests() -> TestSuite {
  describe("The headlines contract", setup(start_fake, teardown: stop_fake), [
    it("holds for the fake", fn(_fake: ServerHandle) {
      // Act
      let headlines = feed(contract_port, "/v2/headlines")

      // Assert
      match_headlines(headlines)
    }),
    real_service_test(get("NEWS_HEADLINES_URL")),
  ])
}

/// Passes when the feed answers at least one headline with a title and a
/// URL: the shape that the app needs.
fn match_headlines(feed: ClientRequest) -> Result(AssertionResult, String) {
  let count = get_headlines(feed) |> map(length)

  count
  |> map(fn(count) { count > 0 })
  |> should
  |> be_equal(Ok(True))
  |> or_fail_with("the feed should answer at least one headline")
}

fn real_service_test(url: Result(String, Nil)) -> ContextNode(ServerHandle) {
  case url {
    Ok(text) ->
      it("holds for the real service", fn(_fake: ServerHandle) {
        // Act
        use headlines <- try(real_feed(text))
        // Assert
        match_headlines(headlines)
      })
    Error(Nil) ->
      skip("holds for the real service", fn(_fake: ServerHandle) {
        // Act
        let failure = "Set NEWS_HEADLINES_URL to run it"

        // Assert
        Error(failure)
      })
  }
}

/// The request of the real headlines feed at `text`, with the timeouts
/// of the app.
fn real_feed(text: String) -> Result(ClientRequest, String) {
  use parsed <- try(
    parse(text) |> replace_error("NEWS_HEADLINES_URL is not a URL"),
  )
  use host <- try(to_result(parsed.host, "NEWS_HEADLINES_URL has no host"))
  let scheme = scheme_of(parsed)
  Ok(feed_request(
    scheme,
    host,
    unwrap(parsed.port, default_port(scheme)),
    parsed.path,
  ))
}

fn scheme_of(parsed: Uri) -> Scheme {
  case parsed.scheme {
    Some("http") -> Http
    _ -> Https
  }
}

fn default_port(scheme: Scheme) -> Int {
  case scheme {
    Http -> 80
    Https -> 443
  }
}

fn start_fake() -> Result(ServerHandle, String) {
  start_with_config(contract_port, news_routes())
  |> map_error(inspect)
}

fn stop_fake(fake: ServerHandle) -> Result(Nil, String) {
  stop(fake)
  Ok(Nil)
}
