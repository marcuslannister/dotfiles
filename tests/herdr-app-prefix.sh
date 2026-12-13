#!/usr/bin/env bash
# The key table of the Herdr app's prefix mod.
set -euo pipefail

command -v node > /dev/null || { echo "herdr-app-prefix: skipped, node not installed" >&2; exit 0; }
node "$(dirname "${BASH_SOURCE[0]}")/../.config/herdr-app/mods/prefix/test.mjs"
