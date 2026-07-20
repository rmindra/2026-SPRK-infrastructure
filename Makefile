# =============================================================================
# SPRK — Infrastructure Makefile
# =============================================================================
# Usage (all from this directory):
#   make dev      → One command: setup + build + start everything
#   make reset    → Wipe all data and start completely fresh
#   make down     → Stop all containers (keeps DB data)
#   make logs     → Tail live logs from all containers
#   make ps       → Show container status
#   make demo     → Start demo stack with pre-built registry images
# =============================================================================

# Paths
COMPOSE_FILE_DEV  := docker/docker-compose.dev.yml
COMPOSE_FILE_DEMO := docker/docker-compose.demo.yml
ENV_FILE          := env/.env
ENV_EXAMPLE       := env/.env.compose.dev.example

# Docker Compose base commands (always use --env-file so vars are never missing)
DC_DEV  := docker compose -f $(COMPOSE_FILE_DEV)  --env-file $(ENV_FILE)
DC_DEMO := docker compose -f $(COMPOSE_FILE_DEMO) --env-file $(ENV_FILE)

.DEFAULT_GOAL := help

# ---------------------------------------------------------------------------
# help
# ---------------------------------------------------------------------------
.PHONY: help
help:
	@echo ""
	@echo "  SPRK Infrastructure"
	@echo "  ─────────────────────────────────────────────────────"
	@echo "  make dev      One command: auto-setup + build + start (safe to re-run)"
	@echo "  make reset    ⚠  Wipe ALL data and start completely fresh"
	@echo "  make down     Stop containers, keep DB data (volumes)"
	@echo "  make logs     Follow live logs from all containers"
	@echo "  make ps       Show running container status"
	@echo "  make demo     Start demo stack with registry images"
	@echo "  ─────────────────────────────────────────────────────"
	@echo ""

# ---------------------------------------------------------------------------
# dev — THE one command to rule them all
#   1. Auto-creates env/.env from example if it doesn't exist
#   2. Stops any running containers (avoids "name already in use" errors)
#   3. Builds images from local source and starts everything
# ---------------------------------------------------------------------------
.PHONY: dev
dev:
	@# ── Step 1: Auto-create .env from example if missing ──────────────────
	@if [ ! -f $(ENV_FILE) ]; then \
		cp $(ENV_EXAMPLE) $(ENV_FILE); \
		echo ""; \
		echo "  📄  env/.env not found — auto-created from example."; \
		echo "      Default password: YourStrong!Passw0rd (edit env/.env to change it)"; \
		echo ""; \
	fi
	@# ── Step 2: Stop existing containers (no more "Conflict" errors) ──────
	@echo "  ⏹   Stopping any running containers..."
	@$(DC_DEV) down 2>/dev/null || true
	@# ── Step 3: Build from source and start all services ─────────────────
	@echo "  🔨  Building images and starting all services..."
	@$(DC_DEV) up --build -d
	@echo ""
	@echo "  ✅  Dev stack is up!"
	@echo "  Frontend  →  http://localhost:$$(grep -m1 '^FRONTEND_PORT' $(ENV_FILE) | cut -d= -f2)"
	@echo "  Backend   →  http://localhost:$$(grep -m1 '^BACKEND_PORT' $(ENV_FILE) | cut -d= -f2)"
	@echo "  Swagger   →  http://localhost:$$(grep -m1 '^BACKEND_PORT' $(ENV_FILE) | cut -d= -f2)/swagger"
	@echo ""
	@echo "  💡  Run 'make logs' to see live output. DB migration runs automatically on start."
	@echo ""

# ---------------------------------------------------------------------------
# reset — full clean slate (DESTROYS all DB data)
# ---------------------------------------------------------------------------
.PHONY: reset
reset:
	@echo ""
	@echo "  ⚠   RESET: Stopping containers and deleting ALL volumes (DB data will be lost)."
	@echo ""
	@$(DC_DEV) down -v 2>/dev/null || true
	@$(MAKE) dev

# ---------------------------------------------------------------------------
# demo — use pre-built images from registry
# ---------------------------------------------------------------------------
.PHONY: demo
demo:
	@if [ ! -f $(ENV_FILE) ]; then \
		cp $(ENV_EXAMPLE) $(ENV_FILE); \
	fi
	$(DC_DEMO) up -d
	@echo ""
	@echo "  ✅  Demo stack is up!"
	@echo "  Frontend  →  http://localhost:80"
	@echo "  Backend   →  http://localhost:5006"
	@echo ""

# ---------------------------------------------------------------------------
# down — stop containers, keep volumes
# ---------------------------------------------------------------------------
.PHONY: down
down:
	@echo "Stopping dev stack…"
	@$(DC_DEV) down 2>/dev/null || true
	@echo "Stopping demo stack…"
	@$(DC_DEMO) down 2>/dev/null || true

# ---------------------------------------------------------------------------
# logs — follow all container logs
# ---------------------------------------------------------------------------
.PHONY: logs
logs:
	@if [ ! -f $(ENV_FILE) ]; then cp $(ENV_EXAMPLE) $(ENV_FILE); fi
	$(DC_DEV) logs -f

# ---------------------------------------------------------------------------
# ps — show container status
# ---------------------------------------------------------------------------
.PHONY: ps
ps:
	@if [ ! -f $(ENV_FILE) ]; then cp $(ENV_EXAMPLE) $(ENV_FILE); fi
	$(DC_DEV) ps
