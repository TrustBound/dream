# Constraint Matrix Analysis

## What Each Package Requires

This table shows the version constraints each package places on shared dependencies.

| Package (version)               | dream_errors | dream_http_server | dream_socket_server | gleam_erlang | gleam_http | gleam_json | gleam_otp | gleam_stdlib | gleam_time | gleam_yielder | marceau | simplifile | dream_config | dream_http_client | dream_json | dream_opensearch | dream_quality | dream_snippets | dream_standards | dream_test | envoy    |
|---------------------------------|--------------|-------------------|---------------------|--------------|------------|------------|-----------|--------------|------------|---------------|---------|------------|--------------|-------------------|------------|------------------|---------------|----------------|-----------------|------------|----------|
| dream_errors (2.0.0)            | -            | -                 | -                   | -            | -          | -          | -         | >= 1.0.0     | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| dream_http_server (2.1.0)       | -            | -                 | >= 1.0.1            | >= 1.0.0     | >= 4.0.0   | -          | >= 1.2.0  | >= 1.0.0     | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| dream_socket_server (1.0.1)     | -            | -                 | -                   | >= 1.0.0     | -          | -          | >= 1.2.0  | >= 1.0.0     | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| gleam_erlang (1.3.0)            | -            | -                 | -                   | -            | -          | -          | -         | >= 0.53.0    | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| gleam_http (4.5.0)              | -            | -                 | -                   | -            | -          | -          | -         | >= 0.45.0    | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| gleam_json (3.1.0)              | -            | -                 | -                   | -            | -          | -          | -         | >= 0.51.0    | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| gleam_otp (1.3.0)               | -            | -                 | -                   | >= 1.0.0     | -          | -          | -         | >= 0.60.0    | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| gleam_stdlib (1.3.2)            | -            | -                 | -                   | -            | -          | -          | -         | -            | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| gleam_time (1.12.0)             | -            | -                 | -                   | -            | -          | -          | -         | >= 1.3.0     | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| gleam_yielder (1.1.0)           | -            | -                 | -                   | -            | -          | -          | -         | >= 0.34.0    | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| marceau (1.3.0)                 | -            | -                 | -                   | -            | -          | -          | -         | -            | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| simplifile (2.7.0)              | -            | -                 | -                   | -            | -          | -          | -         | >= 0.34.0    | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| dream_config (2.0.0) [dev]      | -            | -                 | -                   | -            | -          | -          | -         | >= 1.0.0     | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | >= 1.0.0 |
| dream_http_client (6.0.1) [dev] | -            | -                 | -                   | >= 1.1.0     | >= 4.3.0   | >= 3.0.1   | >= 1.2.0  | >= 1.0.0     | -          | >= 1.1.0      | -       | >= 2.3.0   | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| dream_json (2.0.0) [dev]        | -            | -                 | -                   | -            | -          | >= 2.0.0   | -         | >= 1.0.0     | >= 1.5.0   | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| dream_opensearch (4.0.0) [dev]  | -            | -                 | -                   | -            | >= 4.3.0   | >= 2.0.0   | -         | >= 1.0.0     | -          | -             | -       | -          | -            | >= 6.0.0          | -          | -                | -             | -              | -               | -          | -        |
| dream_quality (1.0.0) [dev]     | >= 2.0.0     | -                 | -                   | -            | -          | >= 3.0.0   | -         | >= 1.0.0     | -          | -             | -       | >= 2.7.0   | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| dream_snippets (1.0.0) [dev]    | -            | -                 | -                   | -            | -          | -          | -         | >= 1.0.0     | -          | -             | -       | >= 2.4.0   | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| dream_standards (1.0.0) [dev]   | -            | -                 | -                   | -            | -          | -          | -         | >= 1.0.0     | -          | -             | -       | -          | -            | -                 | -          | -                | >= 1.0.0      | -              | -               | -          | -        |
| dream_test (3.1.0) [dev]        | -            | -                 | -                   | >= 1.0.0     | -          | >= 3.0.2   | >= 1.1.0  | >= 0.60.0    | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |
| envoy (1.2.0) [dev]             | -            | -                 | -                   | -            | -          | -          | -         | >= 0.34.0    | -          | -             | -       | -          | -            | -                 | -          | -                | -             | -              | -               | -          | -        |

## Bottleneck Analysis

These packages are forcing the highest minimum versions:

- **dream_errors**: Minimum >= 2.0.0 (forced by: dream_quality)
- **dream_socket_server**: Minimum >= 1.0.1 (forced by: dream_http_server)
- **gleam_erlang**: Minimum >= 1.1.0 (forced by: dream_http_client)
- **gleam_http**: Minimum >= 4.3.0 (forced by: dream_http_client, dream_opensearch)
- **gleam_json**: Minimum >= 3.0.2 (forced by: dream_test)
- **gleam_otp**: Minimum >= 1.2.0 (forced by: dream_http_server, dream_socket_server, dream_http_client)
- **gleam_stdlib**: Minimum >= 1.3.0 (forced by: gleam_time)
- **gleam_time**: Minimum >= 1.5.0 (forced by: dream_json)
- **gleam_yielder**: Minimum >= 1.1.0 (forced by: dream_http_client)
- **simplifile**: Minimum >= 2.7.0 (forced by: dream_quality)
- **dream_http_client**: Minimum >= 6.0.0 (forced by: dream_opensearch)
- **dream_quality**: Minimum >= 1.0.0 (forced by: dream_standards)
- **envoy**: Minimum >= 1.0.0 (forced by: dream_config)



## Interpretation

- If you want to support older versions of a dependency, you need to also
  support older versions of the packages that force it higher.
- Packages marked with `-` don't have a direct dependency on that column's package.
- Packages marked with `[dev]` are dev-dependencies.