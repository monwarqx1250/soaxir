#!/usr/bin/env bash
# Stop the Docker Compose stack.

set -euo pipefail
# shellcheck source=scripts/common.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

has_compose || die "Docker Compose is required."

log "Stopping containers"
compose down
success "Stack stopped"
