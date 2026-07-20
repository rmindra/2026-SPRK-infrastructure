# 2026-SPRK Infrastructure

This repo provides the **Docker Compose infrastructure** for running the full 2026-SPRK stack:
**ASP.NET backend**, **React + Vite + TypeScript frontend**, and a **PostgreSQL database**.

---

## Tech Stack

| Layer    | Technology                                        |
|----------|---------------------------------------------------|
| Database | PostgreSQL 16 Alpine (Docker)                     |
| Backend  | ASP.NET Core (Docker, port 5006)                  |
| Frontend | React + Vite + TypeScript (nginx, port 5173 dev / 80 demo) |
| Orchestration | Docker Compose + Makefile                    |

---

## Prerequisites

- **Docker** & **Docker Compose** installed and running.
- The three repos cloned **side by side** (same parent folder):

```
parent/
├── 2026-SPRK-backend/
├── 2026-SPRK-frontend/
└── 2026-SPRK-infrastructure/   ← you are here
```

---

## Quick Start (Dev Mode)

> Builds images from local source code. Use this during active development.

### 1. First-time setup — create your `.env` file

```bash
make setup
```

This copies `env/.env.compose.dev.example` → `env/.env`.
Open `env/.env` and set a secure `POSTGRES_PASSWORD` before running.

### 2. Launch the full stack

```bash
make dev
```

That's it. Docker will build and start all three services.

| Service  | URL                                        |
|----------|--------------------------------------------|
| Frontend | http://localhost:5173 (or `FRONTEND_PORT`) |
| Backend  | http://localhost:5006 (or `BACKEND_PORT`)  |
| Database | localhost:5432 (or `DB_PORT`)              |

> The backend automatically creates the `SPRK` database and runs EF Core migrations on startup.

---

## Demo / Production Mode

> Uses pre-built images from a container registry. No local source required.

1. Make sure images are published to the registry and update image names in
   `docker/docker-compose.demo.yml`.
2. Run:

```bash
make demo
```

---

## All Available Commands

| Command      | Description                                              |
|--------------|----------------------------------------------------------|
| `make setup` | Copy env example to `env/.env` (first-time only)        |
| `make dev`   | Build from source & start full dev stack                 |
| `make demo`  | Start demo stack with pre-built registry images          |
| `make down`  | Stop all containers (volumes are preserved)              |
| `make logs`  | Follow live logs from all containers                     |
| `make ps`    | Show status of running containers                        |
| `make clean` | ⚠ Stop containers **and delete all volumes** (DB data gone!) |

---

## Environment Variables

All variables are set in **`env/.env`** (copy from `env/.env.compose.dev.example`).

| Variable               | Default               | Description                                            |
|------------------------|-----------------------|--------------------------------------------------------|
| `COMPOSE_PROJECT_NAME` | `sprk-dev`            | Docker Compose project name                            |
| `POSTGRES_USER`        | `postgres`            | PostgreSQL username                                    |
| `POSTGRES_PASSWORD`    | *(required)*          | PostgreSQL password — **change this!**                 |
| `POSTGRES_DB`          | `SPRK`                | PostgreSQL database name                               |
| `DB_PORT`              | `5432`                | PostgreSQL host port                                   |
| `BACKEND_PORT`         | `5006`                | Backend host port                                      |
| `FRONTEND_PORT`        | `5173`                | Frontend host port                                     |
| `VITE_API_BASE_URL`    | `http://localhost:5006` | API base URL baked into frontend build               |

> **Note:** `VITE_API_BASE_URL` is baked into the frontend image at build time (Vite ARG).
> Change it before running `make dev` if your backend is on a different port/host.

---

## Project Structure

```
2026-SPRK-infrastructure/
├── Makefile                        ← one-command launcher (start here!)
├── docker/
│   ├── docker-compose.dev.yml      ← dev: builds from source, PostgreSQL
│   ├── docker-compose.demo.yml     ← demo/prod: uses registry images, PostgreSQL
│   └── init-db.sql                 ← reference only (EF Core handles DB creation)
└── env/
    ├── .env                        ← your local config (git-ignored)
    ├── .env.compose.dev.example    ← template for docker-compose env vars
    ├── .env.backend.example        ← reference for backend-only env vars
    └── .env.frontend.example       ← reference for frontend-only env vars
```

---

## Related Repos

| Repo | Description |
|------|-------------|
| [`2026-SPRK-backend`](../2026-SPRK-backend/README.md) | ASP.NET Core API — endpoints, entities, PostgreSQL migrations |
| [`2026-SPRK-frontend`](../2026-SPRK-frontend/README.md) | React + Vite + TypeScript UI — local dev, proxy config |

> Each repo also has its own README with instructions for running **without Docker** (local `dotnet run` / `npm run dev`).

---

## Contributing (optional)

Pull requests are welcome. For major changes, please open an issue first.

---

## License

UNLICENSED (internal project).
