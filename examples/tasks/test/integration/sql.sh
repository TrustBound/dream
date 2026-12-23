# Proves the queries of the sql/ folders of src/ and the code that Dream Model
# makes from them: each sql.gleam must be what Dream Model generates, and
# "make models" must run. The test-integration target of the Makefile runs
# this script from the example folder, after the migrations.
set -eu
export DATABASE_URL="postgres://postgres:postgres@localhost:5437/tasks_db?sslmode=disable"
python3 ../../scripts/generate_models.py --check
make models
