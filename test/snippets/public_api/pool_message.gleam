//// Stands in for a hidden module of dream_postgres in the public API
//// snippets: the messages of a pool.

pub type PoolMessage(settings) {
  Configure(settings: settings)
}
