#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/_env.bash"
cd "$REPO_ROOT"
if [ -z "${DISPLAY:-}" ]; then
  echo "WARNING: DISPLAY is not set. The GUI may not launch inside screen/TTY." >&2
fi
# Prefer TkAgg to avoid backend issues
export MPLBACKEND="${MPLBACKEND:-TkAgg}"
exec python3 view_gui.py