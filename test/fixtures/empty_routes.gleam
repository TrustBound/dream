//// A router with no routes, for the server tests that only start, bind and
//// stop a server.

import dream/router.{type Router, router}

/// A router with no routes. Every request gets the router's 404.
pub fn empty_router() -> Router(context, services) {
  router()
}
