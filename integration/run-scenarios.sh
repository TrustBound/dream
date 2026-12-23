#!/bin/bash
# Runs one example's Cucumber scenarios against a running copy of it.
#
#   run-scenarios.sh NAME PORT MODULE PROTOCOL
#
# NAME     the example's name, for the log file
# PORT     the port the example listens on
# MODULE   the Gleam module to run: main for HTTP, tls_main for HTTPS
# PROTOCOL http1 (plain HTTP, HTTP/1.1) or http2 (HTTPS, HTTP/2 only)
#
# Run it from the example's folder. For http2 it writes a test certificate
# authority and server certificate to build/test_tls first.
#
# The runs also prove the commands of the README of the example:
#
# - test/integration/start.sh, when the example has one, starts the server
#   in place of "gleam run -m MODULE". It runs from the repository root.
# - test/integration/readme.sh, when the example has one, runs once the
#   server answers, with bash, in an empty folder. EXAMPLE holds the path of
#   the example's folder, for commands that run there. Its standard output must
#   be the same as test/integration/readme_output.txt. In the http2 run,
#   test/integration/readme_http2.sh and readme_http2_output.txt do the same
#   against the HTTPS server. The comparison makes three changes that
#   make it the same on every run: the carriage returns of "curl -i" headers
#   are removed, the value of each "date:" header line is replaced with
#   "(the time of the request)", and each UTC timestamp such as
#   2026-01-02T03:04:05.123456Z (a created_at value) is replaced with
#   "(a time)".
#
# The Cucumber scenarios run when the example has a mix.exs.
set -u
NAME=$1
PORT=$2
MODULE=$3
PROTOCOL=$4
ROOT=$(cd "$(dirname "$0")/.." && pwd)
LOG="$PWD/build/${NAME}_${PROTOCOL}_test.log"

if ! output=$(cd "$ROOT/integration/bridge" && gleam build 2>&1); then
  echo "$output"
  echo "Failed to build integration/bridge"
  exit 1
fi

SCHEME=http
CA_FILE=""
# The HTTP/1.1 run has no test certificate: a README command can show what
# a server with a missing certificate does.
rm -rf build/test_tls
if [ "$PROTOCOL" = "http2" ]; then
  SCHEME=https
  CA_FILE="$PWD/build/test_tls/ca.pem"
  erl -noshell -pa "$ROOT"/integration/bridge/build/dev/erlang/*/ebin \
    -eval 'integration_certificates:write(<<"build/test_tls">>), halt().' || exit 1
fi

EXAMPLE=$PWD
export EXAMPLE
START="$EXAMPLE/test/integration/start.sh"
COMMANDS="$EXAMPLE/test/integration/readme.sh"
EXPECTED="$EXAMPLE/test/integration/readme_output.txt"
if [ "$PROTOCOL" = "http2" ]; then
  COMMANDS="$EXAMPLE/test/integration/readme_http2.sh"
  EXPECTED="$EXAMPLE/test/integration/readme_http2_output.txt"
fi

echo "=== $NAME: $PROTOCOL over $SCHEME ==="
# build/server.pid records the server, so that the run stops only this
# server (see example-server.sh).
SERVER="$ROOT/integration/example-server.sh"
PIDFILE="$EXAMPLE/build/server.pid"
if [ "$PROTOCOL" = "http1" ] && [ -f "$START" ]; then
  "$SERVER" start "$PIDFILE" "$LOG" "$PORT" \
    sh -c 'cd "$1" && exec sh "$2"' sh "$ROOT" "$START" || exit 1
else
  "$SERVER" start "$PIDFILE" "$LOG" "$PORT" gleam run -m "$MODULE" || exit 1
fi
trap '"$SERVER" stop "$PIDFILE"' EXIT

for i in $(seq 1 30); do
  if curl -sk "$SCHEME://localhost:$PORT/" > /dev/null 2>&1; then
    break
  fi
  if [ "$i" -eq 30 ]; then
    echo "Server failed to start"
    tail -20 "$LOG"
    exit 1
  fi
  sleep 1
done

if [ -f "$COMMANDS" ]; then
  echo "=== $NAME: the README commands ==="
  WORK=$(mktemp -d)
  if ! (cd "$WORK" && bash "$COMMANDS") > "$WORK.raw" 2>> "$LOG"; then
    echo "The README commands failed. See $LOG."
    exit 1
  fi
  tr -d '\r' < "$WORK.raw" \
    | sed -e 's/^date: .*$/date: (the time of the request)/' \
      -e 's/[0-9]\{4\}-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]\(\.[0-9]*\)\{0,1\}Z/(a time)/g' \
    > "$WORK.times"
  # A time drops the zeros at the end of its fraction, so a body with a time
  # has no fixed length. Hide the content-length of such a response only.
  awk 'NR == FNR {
         if ($0 ~ /^HTTP\//) length_line = 0
         if ($0 ~ /^content-length:/) length_line = FNR
         if (index($0, "(a time)") && length_line) hidden[length_line] = 1
         next
       }
       FNR in hidden { print "content-length: (the length of a body with a time)"; next }
       { print }' "$WORK.times" "$WORK.times" > "$WORK.out"
  if ! diff -u "$EXPECTED" "$WORK.out"; then
    echo "The README commands gave other output than $EXPECTED."
    exit 1
  fi
  rm -rf "$WORK" "$WORK.raw" "$WORK.times" "$WORK.out"
  echo "The README commands gave the expected output."
fi

if [ -f mix.exs ]; then
  mix deps.get > /dev/null 2>&1
  DREAM_TEST_PROTOCOL=$PROTOCOL DREAM_TEST_CA_FILE=$CA_FILE MIX_ENV=test mix test
fi
