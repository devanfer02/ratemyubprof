# ratemyubprof: api/ (Go + Echo) + web/ (Next.js)
# api -> http://localhost:$(API_PORT)/api/v1
# web -> http://localhost:3000

# Override any of these when a port is taken: make setup dev DB_PORT=55432
DB_PORT     ?= 5432
MQ_PORT     ?= 5672
MQ_UI_PORT  ?= 15672
API_PORT    ?= 8080
DEV_API_KEY ?= dev-api-key
export DB_PORT MQ_PORT MQ_UI_PORT

API_CONFIG := api/env.json
API_DB_ENV := api/.db.env
WEB_ENV    := web/.env

# Dev values for api/env.json. The header name matches web/src/services/auth.ts.
API_CONFIG_JQ := .database.port=$$db | .rabbitmq.port=$$mq | .app.port=$$app \
  | .app.apikey=$$key | .app.apikeyheader="RMUBP-API-KEY" \
  | .jwt.atSecretKey="dev-access-secret" | .jwt.atExpiredTime=24 \
  | .jwt.rtSecretKey="dev-refresh-secret" | .jwt.rtExpiredTime=168

.PHONY: help setup dev dev-api dev-web db-up db-down migrate seed test

help:
	@echo "make setup    - install deps, write $(API_CONFIG), $(API_DB_ENV) and $(WEB_ENV)"
	@echo "make dev      - start postgres + rabbitmq, then api and web (Ctrl-C stops all)"
	@echo "make dev-api  - run only the api with air live reload"
	@echo "make dev-web  - run only the Next.js dev server"
	@echo "make db-up    - start dev postgres and rabbitmq"
	@echo "make db-down  - stop dev postgres and rabbitmq"
	@echo "make migrate  - run the api migrations"
	@echo "make seed     - fill the database with seed data"
	@echo "make test     - run api tests"
	@echo ""
	@echo "Ports: DB_PORT=$(DB_PORT) MQ_PORT=$(MQ_PORT) API_PORT=$(API_PORT). Rerun setup after changing them."

# Writes local config only when the file does not exist yet.
setup:
	@[ -f $(API_CONFIG) ] || jq \
		--argjson db $(DB_PORT) --argjson mq $(MQ_PORT) --argjson app $(API_PORT) \
		--arg key "$(DEV_API_KEY)" '$(API_CONFIG_JQ)' \
		api/env.example.json > $(API_CONFIG)
	@[ -f $(API_DB_ENV) ] || printf 'DB_USER=postgres\nDB_PASS=postgres\nDB_HOST=localhost\nDB_PORT=%s\nDB_NAME=ratemyubprof\n' $(DB_PORT) > $(API_DB_ENV)
	@[ -f $(WEB_ENV) ] || printf 'API_BASE_URL=http://localhost:%s/api/v1\nAPI_KEY=%s\nNEXTAUTH_URL=http://localhost:3000\nNEXTAUTH_SECRET=%s\n' \
		$(API_PORT) "$(DEV_API_KEY)" "$$(openssl rand -hex 32)" > $(WEB_ENV)
	cd api && go mod download
	cd web && bun install

db-up:
	docker compose -f compose.dev.yml up -d --wait

db-down:
	docker compose -f compose.dev.yml down

dev: db-up
	@trap 'trap - INT TERM; kill 0' INT TERM; \
	$(MAKE) dev-api & \
	$(MAKE) dev-web & \
	wait

dev-api:
	$(MAKE) -C api air

dev-web:
	cd web && bun run dev

migrate:
	$(MAKE) -C api migrate

seed:
	$(MAKE) -C api seed

test:
	$(MAKE) -C api test
