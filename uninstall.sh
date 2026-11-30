#!/usr/bin/env bash
# Compatibility wrapper — use ./dux-purple.sh uninstall
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$SRC/dux-purple.sh" uninstall "$@"
