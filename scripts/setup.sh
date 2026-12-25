#!/usr/bin/env bash
# First-time local setup: env files, dependencies, infrastructure and migrations.

set -euo pipefail
# shellcheck source=scripts/common.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

need node
need npm

NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]')"
NODE_MINOR="$(node -p 'process.versions.node.split(".")[1]')"
if [[ "$NODE_MAJOR" -lt 20 ]] || [[ "$NODE_MAJOR" -eq 20 && "$NODE_MINOR" -lt 9 ]]; then
  die "Node.js 20.9 or newer is required (found $(node -v))."
fi

log "Using Node.js $(node -v)"

ensure_env_files

install_dependencies() {
  local dir="$1"
  log "Installing dependencies in $dir"
  (
    cd "$dir"
    if [[ -f package-lock.json ]]; then
      npm ci --no-audit --no-fund || npm install --no-audit --no-fund
    else
      npm install --no-audit --no-fund
    fi
  )
}

install_dependencies backend
install_dependencies frontend

log "Generating Prisma client"
(cd backend && npx prisma generate)

if has_compose; then
  log "Starting PostgreSQL and Redis"
  compose up -d db redis
  wait_for_postgres

  log "Applying database migrations"
  (cd backend && npx prisma migrate deploy)

  if [[ "${SEED:-0}" == "1" ]]; then
    log "Seeding demo data"
    (cd backend && npm run seed)
  else
    warn "Skipping demo data. Run 'SEED=1 ./scripts/setup.sh' or 'cd backend && npm run seed' to add it."
  fi
else
  if command -v docker >/dev/null 2>&1; then
    warn "Docker is installed but the daemon is not running, or Compose is unavailable."
  fi
  warn "Start PostgreSQL and Redis yourself, then run:"
  warn "  cd backend && npx prisma migrate deploy"
fi

printf '\n'
success "Setup complete"
log "Start the app with: ./scripts/dev.sh"
log "Or run everything in Docker with: ./scripts/start.sh"
