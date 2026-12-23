//// Architecture reference: dream_opensearch
////
//// Creates a client and indexes one log document.

import dream_opensearch/client.{type Client, type OpenSearchError, new}
import dream_opensearch/document.{index}
import gleam/json.{object, string, to_string}

pub fn create_client() -> Result(Client, OpenSearchError) {
  new("http://localhost:9200")
}

pub fn index_log_entry(
  message: String,
  opensearch: Client,
) -> Result(String, OpenSearchError) {
  let document_json =
    object([#("message", string(message))])
    |> to_string()
  index(opensearch, "logs", "doc-id-123", document_json)
}
