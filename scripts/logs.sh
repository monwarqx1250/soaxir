#!/usr/bin/env bash
# Follow Docker Compose logs.

set -euo pipefail
# shellcheck source=scripts/common.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

has_compose || die "Docker Compose is required."

compose logs -f --tail=200 "$@"
