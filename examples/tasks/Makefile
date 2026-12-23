# Docker Compose database connection URL
DATABASE_URL = postgres://postgres:postgres@localhost:5437/tasks_db?sslmode=disable

.PHONY: run test test-integration test-e2e e2e-install e2e-open e2e-run e2e-test e2e-clean clean db-up db-down db-logs db-shell db-reset db-clear models matcha migrate migrate-down migrate-new build

run:
	@export DATABASE_URL="$(DATABASE_URL)" && gleam run -m main

test:
	@make test-integration

test-integration:
	@echo "=== Running integration tests ==="
	@echo "Stopping the server of an earlier run..."
	@../../integration/example-server.sh stop build/server.pid
	@echo "Starting database..."
	@if [ -z "$$CI" ]; then make db-up > /dev/null 2>&1 || true; else echo "Using the PostgreSQL service of CI"; fi
	@echo "Running migrations..."
	@export DATABASE_URL="$(DATABASE_URL)" && make migrate > /dev/null 2>&1
	@echo "Generating SQL code..."
	@sh test/integration/sql.sh
	@echo "Compiling matcha templates..."
	@make matcha > /dev/null 2>&1
	@echo "Building Gleam application..."
	@rm -rf build/dev build/prod
	@output=$$(make build 2>&1) || { echo "$$output"; exit 1; }
	@echo "Starting server in background..."
	@export DATABASE_URL="$(DATABASE_URL)"; \
	../../integration/run-scenarios.sh tasks 3000 main http1; \
	FIRST_EXIT=$$?; \
	../../integration/run-scenarios.sh tasks 3000 tls_main http2; \
	SECOND_EXIT=$$?; \
	if [ -z "$$CI" ]; then make db-down > /dev/null 2>&1 || true; fi; \
	[ $$FIRST_EXIT -eq 0 ] && [ $$SECOND_EXIT -eq 0 ]

clean:
	@gleam clean
	@rm -rf coverage
	@rm -f erl_crash.dump
	@find build -name "*.beam" -type f -delete 2>/dev/null || true

# Docker Compose commands for PostgreSQL
db-up:
	@docker-compose up -d
	@echo "Waiting for PostgreSQL to be ready..."
	@for i in $$(seq 1 30); do docker-compose exec -T postgres pg_isready -U postgres > /dev/null 2>&1 && break; sleep 1; done

db-down:
	@docker-compose down

db-logs:
	@docker-compose logs -f

# Delete the rows of every table of the app. The Cypress tests run it before
# each test. Needs psql, the PostgreSQL client.
db-clear:
	@psql "$(DATABASE_URL)" -q -c "TRUNCATE task_tags, tasks, tags, projects RESTART IDENTITY CASCADE;"

db-shell:
	@docker-compose exec postgres psql -U postgres -d tasks_db

db-reset:
	@docker-compose down -v
	@docker-compose up -d
	@echo "Waiting for PostgreSQL to be ready..."
	@for i in $$(seq 1 30); do docker-compose exec -T postgres pg_isready -U postgres > /dev/null 2>&1 && break; sleep 1; done
	@export DATABASE_URL="$(DATABASE_URL)" && make migrate > /dev/null 2>&1 || true

create-project-in-db:
	@export DATABASE_URL="$(DATABASE_URL)" && docker-compose exec -T postgres psql -U postgres -d tasks_db -c "INSERT INTO projects (name, description, created_at) VALUES ('$(NAME)', 'Test project', NOW()) RETURNING id;" || true

create-task-in-db:
	@export DATABASE_URL="$(DATABASE_URL)" && docker-compose exec -T postgres psql -U postgres -d tasks_db -c "INSERT INTO tasks (title, description, completed, priority, due_date, position, project_id, created_at, updated_at) VALUES ('$(TITLE)', '', false, 3, NULL, 0, $(PROJECT_ID), NOW(), NOW()) RETURNING id;" || true

create-tag-in-db:
	@export DATABASE_URL="$(DATABASE_URL)" && docker-compose exec -T postgres psql -U postgres -d tasks_db -c "INSERT INTO tags (name, created_at) VALUES ('$(NAME)', NOW()) RETURNING id;" || true

# Generate the model modules from the .sql files with Dream Model
models:
	@export DATABASE_URL="$(DATABASE_URL)" && python3 ../../scripts/generate_models.py

# Compile Matcha templates
matcha:
	@python3 ../../scripts/format_templates.py src && gleam format src

# Migration commands of Dream Migrate (src/migrate.gleam)
migrate:
	@export DATABASE_URL="$(DATABASE_URL)" && gleam run -m migrate -- migrate


migrate-down:
	@export DATABASE_URL="$(DATABASE_URL)" && gleam run -m migrate -- down

migrate-new:
	@export DATABASE_URL="$(DATABASE_URL)" && gleam run -m migrate -- create $(name)

# Build with matcha and models generation
build: matcha models
	@gleam build

# E2E Testing with Cypress
e2e-install:
	@echo "Installing Cypress and dependencies..."
	@npm install

e2e-open:
	@echo "Opening Cypress Test Runner..."
	@npx cypress open

e2e-run:
	@echo "Running Cypress E2E tests..."
	@npx cypress run --config video=false

e2e-test:
	@echo "=== Running E2E tests ==="
	@echo "Installing dependencies..."
	@npm install > /dev/null 2>&1 || true
	@echo "Stopping the server of an earlier run..."
	@../../integration/example-server.sh stop build/server.pid
	@echo "Starting database..."
	@if [ -z "$$CI" ]; then make db-up > /dev/null 2>&1 || true; else echo "Using the PostgreSQL service of CI"; fi
	@echo "Running migrations..."
	@export DATABASE_URL="$(DATABASE_URL)" && make migrate > /dev/null 2>&1
	@echo "Generating SQL code..."
	@export DATABASE_URL="$(DATABASE_URL)" && make models > /dev/null 2>&1
	@echo "Compiling matcha templates..."
	@make matcha > /dev/null 2>&1
	@echo "Building Gleam application..."
	@rm -rf build/dev build/prod
	@output=$$(make build 2>&1) || { echo "$$output"; exit 1; }
	@echo "Starting server in background..."
	@export DATABASE_URL="$(DATABASE_URL)"; \
	../../integration/example-server.sh start build/server.pid build/tasks_e2e.log 3000 \
		gleam run -m main \
		|| { if [ -z "$$CI" ]; then make db-down > /dev/null 2>&1 || true; fi; exit 1; }; \
	echo "Waiting for server to be ready..."; \
	for i in $$(seq 1 30); do \
		if curl -s http://localhost:3000/ > /dev/null 2>&1; then \
			echo "Server is ready!"; \
			break; \
		fi; \
		if [ $$i -eq 30 ]; then \
			echo "Server failed to start"; \
			tail -20 /tmp/tasks_e2e.log; \
			../../integration/example-server.sh stop build/server.pid; \
			if [ -z "$$CI" ]; then make db-down > /dev/null 2>&1 || true; fi; \
			exit 1; \
		fi; \
		sleep 1; \
	done; \
	echo "Running Cypress E2E tests..."; \
	npm run test:e2e; \
	TEST_EXIT=$$?; \
	echo "Stopping server..."; \
	../../integration/example-server.sh stop build/server.pid; \
	if [ -z "$$CI" ]; then make db-down > /dev/null 2>&1 || true; fi; \
	exit $$TEST_EXIT

e2e-clean:
	@echo "Cleaning Cypress artifacts..."
	@rm -rf cypress/screenshots
	@rm -rf cypress/videos
	@rm -rf cypress/downloads

