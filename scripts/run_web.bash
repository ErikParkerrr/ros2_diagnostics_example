#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/_env.bash"
cd "$REPO_ROOT"
exec python3 web/run_web.py "${DIAG_WEB_PORT}"