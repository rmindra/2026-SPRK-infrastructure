# 2026-SPRK Infrastructure

This repo provides the **Docker Compose infrastructure** for running the full 2026-SPRK stack:
**ASP.NET backend**, **React + Vite + TypeScript frontend**, and a **PostgreSQL database**.

---

## Prerequisites

- **Docker** & **Docker Compose** installed and running
- The three repos cloned **side by side** (same parent folder):

```
parent/
├── 2026-SPRK-backend/
├── 2026-SPRK-frontend/
└── 2026-SPRK-infrastructure/   ← you are here
```

---

## 🚀 Quickstart — One Command

```bash
make dev
```

That's it. This single command will:

1. **Auto-create `env/.env`** from the example file if it doesn't exist yet
2. **Stop any running containers** to prevent naming conflicts
3. **Build images** from local source code (`2026-SPRK-backend` & `2026-SPRK-frontend`)
4. **Start all services** (PostgreSQL → Backend → Frontend)
5. **Apply database migrations automatically** on backend startup

| Service  | URL                                        |
|----------|--------------------------------------------|
| Frontend | http://localhost:5173                       |
| Backend  | http://localhost:5006                       |
| Swagger  | http://localhost:5006/swagger               |
| Database | `localhost:5432` (internal to Docker)      |

> **Safe to re-run.** `make dev` can be called any time — it stops the old stack first then rebuilds.

---

## All Available Commands

| Command       | Description                                                              |
|---------------|--------------------------------------------------------------------------|
| `make dev`    | ⭐ One command: auto-setup + build + start full dev stack                |
| `make reset`  | ⚠ **Wipe all data** and start completely fresh (deletes DB volumes)     |
| `make down`   | Stop all containers, **keep** DB data (volumes preserved)               |
| `make logs`   | Follow live logs from all containers (`Ctrl+C` to stop)                 |
| `make ps`     | Show running container status                                            |
| `make demo`   | Start demo stack with pre-built registry images                          |

---

## Environment Variables

Variables live in **`env/.env`** — auto-created by `make dev` on first run.

To customise (e.g. change the database password), edit `env/.env` before running:

```bash
# env/.env
COMPOSE_PROJECT_NAME=sprk-dev

POSTGRES_USER=postgres
POSTGRES_PASSWORD=YourStrong!Passw0rd   # ← change this
POSTGRES_DB=SPRK
DB_PORT=5432

BACKEND_PORT=5006
FRONTEND_PORT=5173
VITE_API_BASE_URL=http://localhost:5006
```

After changing the password, run `make reset` to apply the change (this wipes and recreates the database).

| Variable               | Default                    | Description                              |
|------------------------|----------------------------|------------------------------------------|
| `POSTGRES_USER`        | `postgres`                 | PostgreSQL username                      |
| `POSTGRES_PASSWORD`    | `YourStrong!Passw0rd`      | PostgreSQL password                      |
| `POSTGRES_DB`          | `SPRK`                     | PostgreSQL database name                 |
| `DB_PORT`              | `5432`                     | PostgreSQL host port                     |
| `BACKEND_PORT`         | `5006`                     | Backend host port                        |
| `FRONTEND_PORT`        | `5173`                     | Frontend host port                       |
| `VITE_API_BASE_URL`    | `http://localhost:5006`    | API URL baked into the frontend build    |

---

## Troubleshooting

### Tables don't exist / 500 errors after `make dev`

This can happen if the previous database volume was initialised with a different password.
Fix it by doing a full reset (this will wipe all data):

```bash
make reset
```

Then check `make logs` to see the backend migration output. Look for:
```
✔ Database 'SPRK' already exists.
✔ Database migrations applied successfully.
```

### Port already in use

Check what's running and stop it:
```bash
make ps
make down
```

### See backend errors clearly

```bash
docker logs sprk-backend
```

The backend now **fails fast** with a clear error message if it cannot connect to the database — no more silent failures.

---

## Tech Stack

| Layer         | Technology                                           |
|---------------|------------------------------------------------------|
| Database      | PostgreSQL 16 Alpine                                 |
| Backend       | ASP.NET Core (.NET 10), Npgsql EF Core, auto-migrate |
| Frontend      | React + Vite + TypeScript, served via nginx          |
| Orchestration | Docker Compose + Makefile                            |

---

## Project Structure

```
2026-SPRK-infrastructure/
├── Makefile                        ← one-command launcher (start here!)
├── docker/
│   ├── docker-compose.dev.yml      ← dev: builds from local source
│   ├── docker-compose.demo.yml     ← demo/prod: uses registry images
│   └── init-db.sql                 ← PostgreSQL reference (EF Core handles schema)
└── env/
    ├── .env                        ← your local config (git-ignored, auto-created)
    └── .env.compose.dev.example    ← template with default values
```

---

## Related Repos

| Repo | Description |
|------|-------------|
| [`2026-SPRK-backend`](../2026-SPRK-backend/README.md) | ASP.NET Core API — endpoints, entities, PostgreSQL migrations |
| [`2026-SPRK-frontend`](../2026-SPRK-frontend/README.md) | React + Vite + TypeScript — UI, proxy config |

---

## License

UNLICENSED (internal project).
