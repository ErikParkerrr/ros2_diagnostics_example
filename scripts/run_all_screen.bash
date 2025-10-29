#!/usr/bin/env bash
# Start all components in a detached GNU screen session with named windows
set -euo pipefail

SESSION_NAME="${SESSION_NAME:-ros2diag}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

# Check screen is available
if ! command -v screen >/dev/null 2>&1; then
  echo "ERROR: screen is not installed. Run scripts/install.bash first." >&2
  exit 1
fi

# Start a detached session
if screen -list | grep -q "\.${SESSION_NAME}\t"; then
  echo "Session '${SESSION_NAME}' already exists. Attaching..."
  exec screen -r "$SESSION_NAME"
fi

screen -dmS "$SESSION_NAME"

# Helper to create a window: name and command
newwin() {
  local name="$1"; shift
  # Use bash -lc to run with login semantics and keep window open
  screen -S "$SESSION_NAME" -X screen -t "$name" bash -lc "$*; exec bash"
}

# Windows
newwin sim        "${SCRIPT_DIR}/run_sim.bash"
newwin aggregator "${SCRIPT_DIR}/run_aggregator.bash"
newwin rqt        "${SCRIPT_DIR}/run_rqt_monitor.bash"
newwin rosbridge  "${SCRIPT_DIR}/run_rosbridge.bash"
newwin foxglove   "${SCRIPT_DIR}/run_foxglove_bridge.bash"
newwin web        "${SCRIPT_DIR}/run_web.bash"
# GUI may not work in TTY; it will warn if DISPLAY is missing
newwin gui        "${SCRIPT_DIR}/run_gui.bash"

# Info window
IP_HINT="$(hostname -I 2>/dev/null | awk '{print $1}')"
newwin info       "echo 'Cockpit (if installed):   http://'\"${IP_HINT}\"':9090'; \
                    echo 'Web dashboard:             http://'\"${IP_HINT}\"':'\"${DIAG_WEB_PORT:-8000}\"'/?ws=ws://'\"${IP_HINT}\"':'\"${ROSBRIDGE_PORT:-9090}\"; \
                    echo 'rosbridge websocket:       ws://'\"${IP_HINT}\"':'\"${ROSBRIDGE_PORT:-9090}\"; \
                    echo 'foxglove bridge websocket: ws://'\"${IP_HINT}\"':'\"${FOXGLOVE_PORT:-8765}\"; \
                    echo ''; echo 'Press Ctrl-a d to detach. Ctrl-a w to list windows.'"

# Attach
exec screen -r "$SESSION_NAME"