# ratemyubprof

Rate Universitas Brawijaya professors.

![view](web/public/assets/view.png)

| Folder | What it is | Was |
|---|---|---|
| `api/` | Go + Echo service, PostgreSQL, RabbitMQ | `ratemyubprof` |
| `web/` | Next.js frontend | `ratemyubprof-client` |

`ratemyubprof-client` is archived. Its full commit history lives here under `web/`.

## Run locally

Needs Go, [air](https://github.com/air-verse/air), Bun, jq and Docker.

```sh
make setup     # install deps, write local api and web config
make dev       # postgres + rabbitmq + api (:8080) + web (:3000), Ctrl-C stops all
make migrate   # create tables (needs the database up: make db-up)
make seed      # fill seed data
```

`setup` writes `api/env.json`, `api/.db.env` and the web env file with matching dev values. It only creates files that are missing.

If a local Postgres already uses 5432, pass another port to both commands: `make setup dev DB_PORT=55432`. `make help` lists every target and port variable.

The dev container config lives in `.devcontainer/`. `api/compose.yml` is still the production stack.
