# =============================================================================
# SPRK — Infrastructure Makefile
# =============================================================================
# Usage:
#   make setup   → copy env example on first run
#   make dev     → build & start the full dev stack (db + backend + frontend)
#   make demo    → start demo/production stack (uses pre-built registry images)
#   make down    → stop and remove all containers
#   make logs    → tail logs from all containers
#   make ps      → show running containers
#   make clean   → stop containers and remove volumes (DESTROYS DB DATA)
# =============================================================================

# Paths
COMPOSE_FILE_DEV  := docker/docker-compose.dev.yml
COMPOSE_FILE_DEMO := docker/docker-compose.demo.yml
ENV_FILE          := env/.env
ENV_EXAMPLE       := env/.env.compose.dev.example

# Docker Compose base commands
DC_DEV  := docker compose -f $(COMPOSE_FILE_DEV)  --env-file $(ENV_FILE)
DC_DEMO := docker compose -f $(COMPOSE_FILE_DEMO) --env-file $(ENV_FILE)

.DEFAULT_GOAL := help

# ---------------------------------------------------------------------------
# help
# ---------------------------------------------------------------------------
.PHONY: help
help:
	@echo ""
	@echo "  SPRK Infrastructure — available commands:"
	@echo ""
	@echo "  make setup    Copy .env.compose.dev.example → env/.env  (first-time setup)"
	@echo "  make dev      Build images from source & start full dev stack"
	@echo "  make demo     Start demo stack using pre-built registry images"
	@echo "  make down     Stop all containers (keeps volumes)"
	@echo "  make logs     Tail logs from all running containers"
	@echo "  make ps       Show status of all containers"
	@echo "  make clean    Stop containers & DELETE all volumes  ⚠ destroys DB data"
	@echo ""

# ---------------------------------------------------------------------------
# setup — one-time first-run helper
# ---------------------------------------------------------------------------
.PHONY: setup
setup:
	@if [ -f $(ENV_FILE) ]; then \
		echo "✔  $(ENV_FILE) already exists. Skipping copy."; \
	else \
		cp $(ENV_EXAMPLE) $(ENV_FILE); \
		echo "✔  Created $(ENV_FILE) from example. Edit it before running 'make dev'."; \
	fi

# ---------------------------------------------------------------------------
# dev — build from local source repos
# ---------------------------------------------------------------------------
.PHONY: dev
dev: _check-env
	$(DC_DEV) up --build -d
	@echo ""
	@echo "  ✅  Dev stack is up!"
	@echo "  Frontend  →  http://localhost:$$(grep FRONTEND_PORT $(ENV_FILE) | cut -d= -f2)"
	@echo "  Backend   →  http://localhost:$$(grep BACKEND_PORT  $(ENV_FILE) | cut -d= -f2)"
	@echo ""

# ---------------------------------------------------------------------------
# demo — pull images from registry
# ---------------------------------------------------------------------------
.PHONY: demo
demo: _check-env
	$(DC_DEMO) up -d
	@echo ""
	@echo "  ✅  Demo stack is up!"
	@echo "  Frontend  →  http://localhost:80"
	@echo "  Backend   →  http://localhost:5006"
	@echo ""

# ---------------------------------------------------------------------------
# down — stop containers
# ---------------------------------------------------------------------------
.PHONY: down
down:
	@echo "Stopping dev stack…"
	-$(DC_DEV) down
	@echo "Stopping demo stack…"
	-$(DC_DEMO) down

# ---------------------------------------------------------------------------
# logs — follow logs
# ---------------------------------------------------------------------------
.PHONY: logs
logs: _check-env
	$(DC_DEV) logs -f

# ---------------------------------------------------------------------------
# ps — show container status
# ---------------------------------------------------------------------------
.PHONY: ps
ps:
	$(DC_DEV) ps

# ---------------------------------------------------------------------------
# clean — nuclear option: stop + remove volumes
# ---------------------------------------------------------------------------
.PHONY: clean
clean:
	@echo "⚠  This will DELETE all Docker volumes including the database!"
	@read -p "Are you sure? [y/N]: " confirm && [ "$$confirm" = "y" ] || exit 1
	-$(DC_DEV)  down -v
	-$(DC_DEMO) down -v
	@echo "✔  All containers and volumes removed."

# ---------------------------------------------------------------------------
# internal guard: ensure env file exists
# ---------------------------------------------------------------------------
.PHONY: _check-env
_check-env:
	@if [ ! -f $(ENV_FILE) ]; then \
		echo ""; \
		echo "  ❌  Missing env file: $(ENV_FILE)"; \
		echo "  Run  'make setup'  first to create it from the example."; \
		echo ""; \
		exit 1; \
	fi
