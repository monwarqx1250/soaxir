#!/usr/bin/env bash
# Shared helpers for the project scripts.
# Compatible with the Bash 3.2 that ships with macOS.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ -t 1 ]]; then
  BLUE="\033[1;34m"
  GREEN="\033[1;32m"
  YELLOW="\033[1;33m"
  RED="\033[1;31m"
  RESET="\033[0m"
else
  BLUE=""
  GREEN=""
  YELLOW=""
  RED=""
  RESET=""
fi

log() { printf "${BLUE}==>${RESET} %s\n" "$*"; }
success() { printf "${GREEN}✓${RESET} %s\n" "$*"; }
warn() { printf "${YELLOW}!${RESET} %s\n" "$*" >&2; }
die() { printf "${RED}✗${RESET} %s\n" "$*" >&2; exit 1; }

need() {
  command -v "$1" >/dev/null 2>&1 || die "Missing required command: $1"
}

compose() {
  if docker compose version >/dev/null 2>&1; then
    docker compose "$@"
  elif command -v docker-compose >/dev/null 2>&1; then
    docker-compose "$@"
  else
    return 127
  fi
}

has_compose() {
  command -v docker >/dev/null 2>&1 || return 1
  docker info >/dev/null 2>&1 || return 1
  docker compose version >/dev/null 2>&1 || command -v docker-compose >/dev/null 2>&1
}

load_env() {
  if [[ -f .env ]]; then
    # shellcheck disable=SC1091
    . ./.env
  fi
}

ensure_env_file() {
  local src="$1"
  local dst="$2"
  if [[ ! -f "$dst" ]]; then
    cp "$src" "$dst"
    log "Created ${dst#"$ROOT_DIR"/}"
  fi
}

ensure_env_files() {
  ensure_env_file .env.example .env
  ensure_env_file backend/.env.example backend/.env
  ensure_env_file frontend/.env.example frontend/.env.local
  load_env
}

wait_for_postgres() {
  local user="${POSTGRES_USER:-appifylab}"
  local db="${POSTGRES_DB:-appifylab}"
  local attempt=0

  log "Waiting for PostgreSQL to accept connections..."
  until compose exec -T db pg_isready -U "$user" -d "$db" >/dev/null 2>&1; do
    attempt=$((attempt + 1))
    if [[ "$attempt" -ge 60 ]]; then
      die "PostgreSQL did not become ready in time. Check: ./scripts/logs.sh db"
    fi
    sleep 1
  done
  success "PostgreSQL is ready"
}

print_urls() {
  printf '\n'
  success "Frontend:   http://localhost:${FRONTEND_PORT:-3000}"
  success "Backend:    http://localhost:${BACKEND_PORT:-3001}"
  success "API docs:   http://localhost:${BACKEND_PORT:-3001}/docs"
  printf '\n'
}
