# Dependency Compatibility Analysis Report

This is the historical Rangefinder measurement. The release branch now pins Dream Postgres and Dream Quality to the commits in `gleam.toml`. Remeasure both against Hex before promotion to `main`.

**Project**: `.`
**Generated**: 2026-12-22
**Duration**: 8m 50s

## Summary

| Metric              | Value                         |
|---------------------|-------------------------------|
| Packages analyzed   | 21                            |
| Full range found    | 21                            |
| Partial range found | 0                             |
| No range found      | 0                             |
| Skipped             | 0                             |
| Versions tested     | 372                           |
| Versions skipped    | 0 (below theoretical minimum) |

## Test Configuration

**Test commands**:
  - `gleam test`

**Include dev dependencies**: Yes
**Excluded packages**: None
**Resolve only**: No

## Combination Test Result: PASSED

All discovered minimum versions work together!

**Resolved versions at minimums**:

| Package             | Version |
|---------------------|---------|
| dream_config        | 2.0.0   |
| dream_errors        | 2.0.0   |
| dream_http_client   | 6.0.0   |
| dream_http_server   | 2.1.0   |
| dream_json          | 1.0.0   |
| dream_opensearch    | 4.0.0   |
| dream_quality       | 1.0.0   |
| dream_snippets      | 1.0.0   |
| dream_socket_server | 1.0.1   |
| dream_standards     | 1.0.0   |
| dream_test          | 3.0.0   |
| envoy               | 1.2.0   |
| gleam_erlang        | 1.3.0   |
| gleam_http          | 4.3.0   |
| gleam_json          | 3.0.2   |
| gleam_otp           | 1.2.0   |
| gleam_stdlib        | 1.3.0   |
| gleam_time          | 1.7.0   |
| gleam_yielder       | 1.1.0   |
| marceau             | 1.0.0   |
| simplifile          | 2.7.0   |

## Quick Wins

These packages can have their minimum version lowered based on testing:

| Package           | Current Min | Discovered Min | Versions Gained |
|-------------------|-------------|----------------|-----------------|
| dream_json        | 2.0.0       | **1.0.0**      | +10             |
| marceau           | 1.3.0       | **1.0.0**      | +3              |
| dream_http_client | 6.0.1       | **6.0.0**      | +1              |
| dream_test        | 3.1.0       | **3.0.0**      | +1              |

## Recommended gleam.toml

Keep the runtime and development requirements in their respective sections of `gleam.toml`.

### Runtime dependencies <a href="https://github.com/TrustBound/dream/blob/3.0.0/gleam.toml#L42-L57"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```toml
[dependencies]
dream_errors = ">= 2.0.0 and < 3.0.0"
gleam_stdlib = ">= 1.3.0 and < 2.0.0"
# dream's HTTP server: a fork of mist 6.0.3 with HTTP/2 fixes, published under
# its own name with mist's module names.
dream_http_server = ">= 2.1.0 and < 3.0.0"
# Keep the original failure reason when a WebSocket write fails.
dream_socket_server = ">= 1.0.1 and < 2.0.0"
gleam_http = ">= 4.3.0 and < 5.0.0"
gleam_otp = ">= 1.2.0 and < 2.0.0"
gleam_erlang = ">= 1.3.0 and < 2.0.0"
gleam_yielder = ">= 1.1.0 and < 2.0.0"
gleam_json = ">= 3.0.2 and < 4.0.0"
gleam_time = ">= 1.7.0 and < 2.0.0"
marceau = ">= 1.0.0 and < 2.0.0"
simplifile = ">= 2.7.0 and < 3.0.0"
```

### Development dependencies <a href="https://github.com/TrustBound/dream/blob/3.0.0/gleam.toml#L59-L69"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```toml
[dev-dependencies]
dream_quality = ">= 1.0.0 and < 2.0.0"
dream_standards = ">= 1.0.0 and < 2.0.0"
dream_test = ">= 3.0.0 and < 4.0.0"
dream_http_client = ">= 6.0.0 and < 7.0.0"
dream_config = ">= 2.0.0 and < 3.0.0"
dream_json = ">= 1.0.0 and < 3.0.0"
dream_opensearch = ">= 4.0.0 and < 5.0.0"
dream_postgres = { git = "https://github.com/TrustBound/dream_postgres.git", ref = "d8a24a7de43017d998363440a849c475e2869dd9" }
dream_snippets = ">= 1.0.0 and < 2.0.0"
envoy = ">= 1.2.0 and < 2.0.0"
```

## Bottleneck Analysis

These dependencies have version constraints forced by other packages:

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

## Full Compatibility Table

| Package             | Current Constraint   | Lowest | Highest | Available | Tested | Status |
|---------------------|----------------------|--------|---------|-----------|--------|--------|
| dream_errors        | >= 2.0.0 and < 3.0.0 | 2.0.0  | 2.0.0   | 2         | 2      | ✅      |
| dream_http_server   | >= 2.1.0 and < 3.0.0 | 2.1.0  | 2.1.0   | 7         | 7      | ✅      |
| dream_socket_server | >= 1.0.1 and < 2.0.0 | 1.0.1  | 1.0.1   | 2         | 2      | ✅      |
| gleam_erlang        | >= 1.0.0 and < 2.0.0 | 1.3.0  | 1.3.0   | 46        | 46     | ✅      |
| gleam_http          | >= 4.3.0 and < 5.0.0 | 4.3.0  | 4.5.0   | 36        | 36     | ✅      |
| gleam_json          | >= 2.2.0 and < 4.0.0 | 3.0.2  | 3.1.0   | 18        | 18     | ✅      |
| gleam_otp           | >= 1.2.0 and < 2.0.0 | 1.2.0  | 1.3.0   | 39        | 39     | ✅      |
| gleam_stdlib        | >= 1.0.0 and < 2.0.0 | 1.3.0  | 1.3.2   | 106       | 106    | ✅      |
| gleam_time          | >= 1.5.0 and < 2.0.0 | 1.7.0  | 1.12.0  | 15        | 15     | ✅      |
| gleam_yielder       | >= 1.1.0 and < 2.0.0 | 1.1.0  | 1.1.0   | 2         | 2      | ✅      |
| marceau             | >= 1.3.0 and < 2.0.0 | 1.0.0  | 1.3.0   | 4         | 4      | ✅      |
| simplifile          | >= 2.3.0 and < 3.0.0 | 2.7.0  | 2.7.0   | 45        | 45     | ✅      |
| dream_config        | >= 2.0.0 and < 3.0.0 | 2.0.0  | 2.0.0   | 4         | 4      | ✅      |
| dream_http_client   | >= 6.0.1 and < 7.0.0 | 6.0.0  | 6.0.1   | 17        | 17     | ✅      |
| dream_json          | >= 2.0.0 and < 3.0.0 | 1.0.0  | 2.0.0   | 4         | 4      | ✅      |
| dream_opensearch    | >= 4.0.0 and < 5.0.0 | 4.0.0  | 4.0.0   | 5         | 5      | ✅      |
| dream_quality       | 1.0.0                | 1.0.0  | 1.0.0   | 1         | 1      | ✅      |
| dream_snippets      | >= 1.0.0 and < 2.0.0 | 1.0.0  | 1.0.0   | 1         | 1      | ✅      |
| dream_standards     | 1.0.0                | 1.0.0  | 1.0.0   | 1         | 1      | ✅      |
| dream_test          | >= 3.1.0 and < 4.0.0 | 3.0.0  | 3.1.0   | 12        | 12     | ✅      |
| envoy               | >= 1.0.0 and < 2.0.0 | 1.2.0  | 1.2.0   | 5         | 5      | ✅      |

## Resolved Dependencies at Boundaries



What other dependencies resolved to when each package was pinned at its boundaries:



### dream_errors

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### dream_http_server

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### dream_socket_server

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### gleam_erlang

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### gleam_http

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.3.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### gleam_json

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.0.2
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### gleam_otp

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.2.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### gleam_stdlib

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.0
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### gleam_time

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.7.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### gleam_yielder

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### marceau

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.0.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### simplifile

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### dream_config

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### dream_http_client

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.0
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### dream_json

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 1.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### dream_opensearch

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### dream_quality

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### dream_snippets

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### dream_standards

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### dream_test

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.0.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

### envoy

**At lowest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0

**At highest**:
  - dream_config: 2.0.0
  - dream_errors: 2.0.0
  - dream_http_client: 6.0.1
  - dream_http_server: 2.1.0
  - dream_json: 2.0.0
  - dream_opensearch: 4.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_socket_server: 1.0.1
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - envoy: 1.2.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_time: 1.12.0
  - gleam_yielder: 1.1.0
  - marceau: 1.3.0
  - simplifile: 2.7.0



## Methodology

1. Parse `gleam.toml` to extract dependencies
2. Fetch available versions for each package from Hex.pm
3. Build constraint matrix to identify theoretical minimum versions
4. For each package, use binary search to find:
   - **Lowest compatible**: Start from theoretical minimum, search upward
   - **Highest compatible**: Start from newest version, search downward
5. For each version tested:
   - Pin the package to that exact version (`== X.Y.Z`)
   - Open all other packages to `>= 0.0.0`
   - Run `gleam deps download` to verify resolution
   - Run configured test commands
6. Test all discovered minimums together (combination test)
7. Generate reports