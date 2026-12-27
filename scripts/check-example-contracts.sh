#!/bin/sh
# Run from the checkout. Each example owns a separate Gleam project.
# With no arguments run every project. Otherwise specify e.g. database tasks.
set -eu
cd "$(dirname "$0")/.."
root=$PWD
tmp=$(mktemp -d "${TMPDIR:-/tmp}/dream-contracts.XXXXXXXX")
pg=
search=
cleanup() {
  for id in "$pg" "$search"; do
    [ -n "$id" ] || continue
    if [ "$(docker inspect -f '{{index .Config.Labels "dream.contracts"}}' "$id")" = "$tmp" ]; then
      docker stop -t 5 "$id" >/dev/null
    fi
  done
  rm -f "$tmp/contract_boot.beam"
  rmdir "$tmp"
}
trap cleanup EXIT
trap 'exit 1' INT TERM HUP
erlc -Werror -o "$tmp" integration/contract_boot.erl
export ERL_FLAGS="${ERL_FLAGS:-} -pa $tmp"
unset DATABASE_URL CARRIER_TOKEN SIGNING_KEY HOST PORT SITE_URL
start_postgres() {
  if [ -n "$pg" ]; then return; fi
  pg=$(docker run --rm -d --label "dream.contracts=$tmp" \
    -p 127.0.0.1:5435:5432 -p 127.0.0.1:5437:5432 \
    --tmpfs /var/lib/postgresql/data -e POSTGRES_PASSWORD=postgres postgres:17)
  attempts=60
  until docker exec "$pg" pg_isready -h 127.0.0.1 -U postgres >/dev/null; do
    attempts=$((attempts-1))
    if [ "$attempts" -eq 0 ]; then docker logs "$pg"; return 1; fi
    sleep 1
  done
}
start_search() {
  search=$(docker run --rm -d --label "dream.contracts=$tmp" \
    -p 127.0.0.1:9200:9200 -e discovery.type=single-node \
    -e DISABLE_SECURITY_PLUGIN=true -e DISABLE_INSTALL_DEMO_CONFIG=true \
    -e 'OPENSEARCH_JAVA_OPTS=-Xms512m -Xmx512m' \
    -e cluster.routing.allocation.disk.threshold_enabled=false \
    opensearchproject/opensearch:2.19.1)
  attempts=90
  until docker exec "$search" curl -fs 'http://127.0.0.1:9200/_cluster/health?wait_for_status=yellow&timeout=1s' >/dev/null; do
    attempts=$((attempts-1))
    if [ "$attempts" -eq 0 ]; then docker logs "$search"; return 1; fi
    sleep 1
  done
}
if [ "$#" = 0 ]; then
  for project in examples/* integration/bridge; do
    if [ -f "$project/test/example_contracts.gleam" ]; then set -- "$@" "${project##*/}"; fi
  done
fi
result=0
for name do
  case "$name" in
    bridge) project=integration/bridge ;;
    *[!a-z_]*|'') echo "Invalid project name" >&2; exit 1 ;;
    *) project=examples/$name ;;
  esac
  echo "=== $project ==="
  cd "$root/$project"
  test -f test/example_contracts.gleam
  unset DATABASE_URL PORT
  case "$name" in
    database|tasks|multi_format|deployment|recorded_tests)
      start_postgres
      db=dream_example_${name}_db
      port=5435
      if [ "$name" = tasks ]; then db=tasks_db; port=5437; export PORT=3189 HOST=127.0.0.1; fi
      if [ "$name" = deployment ]; then export PORT=3190; fi
      docker exec "$pg" createdb -U postgres "$db"
      export DATABASE_URL="postgres://postgres:postgres@127.0.0.1:$port/$db?sslmode=disable"
      if [ "$name" = recorded_tests ]; then
        export CARRIER_TOKEN=contract-test
        docker exec -i "$pg" psql -v ON_ERROR_STOP=1 -U postgres -d "$db" <priv/schema.sql
      else
        gleam run -m migrate -- migrate
      fi ;;
    configuration)
      export PORT=3188 SITE_URL=https://links.example SIGNING_KEY=0123456789abcdef0123456789abcdef ;;
    search) start_search ;;
  esac
  if ! gleam run -m example_contracts; then
    echo "Failed project $name" >&2
    result=1
  fi
done
exit "$result"
