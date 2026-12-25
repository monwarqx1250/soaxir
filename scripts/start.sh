#!/usr/bin/env bash
# Build and start the whole stack with Docker Compose.

set -euo pipefail
# shellcheck source=scripts/common.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

has_compose || die "Docker Compose is required. Install Docker Desktop or docker-compose."

ensure_env_files

log "Building and starting containers"
if ! compose up -d --build --wait --wait-timeout 180; then
  warn "Compose could not wait for healthy services (older Compose version or a failing health check)."
  warn "Starting without blocking; inspect logs with ./scripts/logs.sh"
  compose up -d --build
fi

print_urls
success "Stack is running"
log "Follow logs with: ./scripts/logs.sh"
log "Stop it with: ./scripts/stop.sh"
