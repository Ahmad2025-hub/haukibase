.PHONY: init up down logs shell migrate test clean backup restore reset

ENV_FILE ?= .env

init:
	chmod +x scripts/*.sh
	./scripts/init-volumes.sh

up: init
	docker compose --env-file $(ENV_FILE) up -d

down:
	docker compose down

logs:
	docker compose logs -f $(SERVICE)

shell:
	docker exec -it supabase-db psql -U postgres -d postgres

migrate:
	@if [ -z "$(FILE)" ]; then \
		echo "Usage: make migrate FILE=migrations/xxx.sql"; \
		exit 1; \
	fi
	./scripts/migrate.sh $(FILE)

migrate-all:
	./scripts/migrate.sh --all

test:
	@if [ -z "$(FILE)" ]; then \
		echo "Usage: make test FILE=tests/xxx.sql"; \
		exit 1; \
	fi
	./scripts/test.sh $(FILE)

test-all:
	./scripts/test.sh --all

reset:
	docker compose down -v
	sudo rm -rf volumes/db/data volumes/storage/* volumes/logs/*

clean:
	docker compose down
	docker system prune -a --volumes -f
