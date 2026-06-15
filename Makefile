# ============================================================================
# BaruaDigital — developer convenience commands
#
# Most commands assume Docker Compose for the backend/database and a local
# Node.js installation for the frontend (Vite dev server runs faster outside
# Docker, but `make up` runs everything in containers too).
# ============================================================================

.PHONY: help up down logs \
        backend-install backend-lint backend-format backend-typecheck backend-test backend-check \
        frontend-install frontend-lint frontend-format frontend-typecheck frontend-test frontend-build frontend-check \
        migrate seed check

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-22s\033[0m %s\n", $$1, $$2}'

## --- Docker -----------------------------------------------------------

up: ## Start db + backend + frontend with Docker Compose
	docker compose up

down: ## Stop and remove containers
	docker compose down

logs: ## Tail logs from all services
	docker compose logs -f

## --- Backend (run from host with a virtualenv, or via `docker compose exec backend ...`) ---

backend-install: ## Install backend dependencies (dev)
	cd backend && pip install -r requirements.txt -r requirements-dev.txt

backend-lint: ## Lint backend with ruff
	cd backend && ruff check .

backend-format: ## Format backend with ruff
	cd backend && ruff format .

backend-typecheck: ## Type-check backend with mypy
	cd backend && mypy app

backend-test: ## Run backend tests with coverage
	cd backend && pytest --cov=app --cov-report=term-missing

backend-check: backend-lint backend-typecheck backend-test ## Run all backend checks

migrate: ## Apply Alembic migrations
	cd backend && alembic upgrade head

seed: ## Seed reference data and templates
	cd backend && python -m app.scripts.seed

## --- Frontend -----------------------------------------------------------

frontend-install: ## Install frontend dependencies
	cd frontend && npm ci

frontend-lint: ## Lint frontend with ESLint
	cd frontend && npm run lint

frontend-format: ## Format frontend with Prettier
	cd frontend && npm run format

frontend-typecheck: ## Type-check frontend with tsc
	cd frontend && npm run type-check

frontend-test: ## Run frontend unit tests
	cd frontend && npm run test

frontend-build: ## Build the frontend for production
	cd frontend && npm run build

frontend-check: frontend-lint frontend-typecheck frontend-test ## Run all frontend checks

## --- Combined -----------------------------------------------------------

check: backend-check frontend-check ## Run all backend and frontend checks (mirrors CI)
