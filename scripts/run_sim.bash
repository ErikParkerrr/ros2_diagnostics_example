#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/_env.bash"
cd "$REPO_ROOT"
exec python3 diagnostics_sim.py