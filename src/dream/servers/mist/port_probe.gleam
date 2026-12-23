//// Internal port availability probe for Mist servers.
////
//// Uses a short TCP connect attempt to determine if a port is already in use.

import gleam/dynamic.{type Dynamic}
import gleam/erlang/atom.{type Atom, create}
import gleam/erlang/charlist.{type Charlist, from_string}
import gleam/option.{type Option, None, Some}
import gleam/result.{map, unwrap}

/// Check whether a port is already in use on the given interface.
///
/// This performs a short TCP connect attempt and returns `True` when a listener
/// is already bound, `False` otherwise. It defaults to `"localhost"` when no
/// interface is provided.
///
/// ## Parameters
///
/// - `interface`: The interface to check. Use `Some("127.0.0.1")`, `Some("0.0.0.0")`,
///   or `Some("localhost")`. Pass `None` to use `"localhost"`.
/// - `port`: The TCP port number to probe.
///
/// This function is intended for internal server startup checks.
///
/// ## Example
///
/// ### Check a port <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_port_probe.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Doc comment example: dream/servers/mist/port_probe.is_in_use
///
/// import dream/servers/mist/port_probe.{is_in_use}
/// import gleam/option.{None}
///
/// pub fn check_port(port: Int) -> Bool {
///   let in_use = is_in_use(None, port)
///   in_use
/// }
/// ```
pub fn is_in_use(interface: Option(String), port: Int) -> Bool {
  let host = get_probe_host(interface)

  let connect_options = [to_dynamic(#(create("active"), False))]

  let ipv4_address = case host {
    "localhost" | "127.0.0.1" | "0.0.0.0" -> Ok(#(127, 0, 0, 1))
    _ -> parse_ipv4_address(from_string(host))
  }

  ipv4_address
  |> map(has_listener(_, port, connect_options))
  |> unwrap(False)
}

fn has_listener(
  address: #(Int, Int, Int, Int),
  port: Int,
  options: List(Dynamic),
) -> Bool {
  start_tcp_connection(address, port, options, 200)
  |> map(stop_probe)
  |> unwrap(False)
}

fn stop_probe(socket: Dynamic) -> Bool {
  // A successful connect proves a listener exists even if it disconnects first.
  let _ = stop_tcp_connection(socket)
  True
}

@external(erlang, "gleam_stdlib", "identity")
fn to_dynamic(value: a) -> Dynamic

@external(erlang, "inet", "parse_ipv4_address")
fn parse_ipv4_address(value: Charlist) -> Result(#(Int, Int, Int, Int), Atom)

@external(erlang, "gen_tcp", "connect")
fn start_tcp_connection(
  address: #(Int, Int, Int, Int),
  port: Int,
  options: List(Dynamic),
  timeout: Int,
) -> Result(Dynamic, Dynamic)

@external(erlang, "gen_tcp", "close")
fn stop_tcp_connection(socket: Dynamic) -> Result(Nil, Dynamic)

fn get_probe_host(interface: Option(String)) {
  case interface {
    Some(value) -> value
    None -> "localhost"
  }
}
