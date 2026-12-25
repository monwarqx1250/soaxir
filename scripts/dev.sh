#!/usr/bin/env bash
# Run the frontend and backend locally with live reload.

set -euo pipefail
# shellcheck source=scripts/common.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

need node
need npm

if [[ ! -d backend/node_modules || ! -d frontend/node_modules ]]; then
  die "Dependencies are missing. Run ./scripts/setup.sh first."
fi

ensure_env_files

if has_compose; then
  log "Starting PostgreSQL and Redis"
  compose up -d db redis
  wait_for_postgres
else
  warn "Docker is not available. Assuming PostgreSQL and Redis are already running."
fi

log "Applying database migrations"
(cd backend && npx prisma migrate deploy) || die "Migrations failed. Is PostgreSQL reachable?"

cleanup() {
  if [[ -n "${BACKEND_PID:-}" ]]; then
    kill "$BACKEND_PID" >/dev/null 2>&1 || true
  fi
  if [[ -n "${FRONTEND_PID:-}" ]]; then
    kill "$FRONTEND_PID" >/dev/null 2>&1 || true
  fi
}
trap cleanup EXIT INT TERM

log "Starting backend on http://localhost:${PORT:-3001}"
(cd backend && npm run dev) &
BACKEND_PID=$!

log "Starting frontend on http://localhost:3000"
(cd frontend && npm run dev) &
FRONTEND_PID=$!

printf '\n'
success "Development servers are running. Press Ctrl+C to stop."
printf '\n'

wait "$BACKEND_PID" "$FRONTEND_PID"
