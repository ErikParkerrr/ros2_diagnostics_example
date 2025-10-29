#!/usr/bin/env bash
# Common environment loader for run scripts
set -euo pipefail

# Resolve repo root based on this file's location
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
export REPO_ROOT

# Temporarily disable nounset while sourcing ROS setup files to avoid
# "AMENT_TRACE_SETUP_FILES: unbound variable" errors from upstream scripts.
__HAD_NOUNSET=0
if set -o | grep -qE '^nounset\s+on$'; then
  __HAD_NOUNSET=1
  set +u
fi

# Source ROS 2 environment
if [ -n "${ROS_DISTRO:-}" ] && [ -f "/opt/ros/${ROS_DISTRO}/setup.bash" ]; then
  source "/opt/ros/${ROS_DISTRO}/setup.bash"
elif [ -f "/opt/ros/humble/setup.bash" ]; then
  source /opt/ros/humble/setup.bash
elif [ -f "/opt/ros/rolling/setup.bash" ]; then
  source /opt/ros/rolling/setup.bash
else
  echo "ERROR: Could not find /opt/ros/<distro>/setup.bash. Please install and source ROS 2." >&2
  exit 1
fi

# Optional: source user workspace overlay if present
if [ -n "${ROS_WS:-}" ] && [ -f "$ROS_WS/install/setup.bash" ]; then
  source "$ROS_WS/install/setup.bash"
fi

# Restore nounset if it was previously enabled
if [ "${__HAD_NOUNSET}" = "1" ]; then
  set -u
fi
unset __HAD_NOUNSET

# Default port for web server
export DIAG_WEB_PORT="${DIAG_WEB_PORT:-8000}"
# Default rosbridge websocket port
export ROSBRIDGE_PORT="${ROSBRIDGE_PORT:-9090}"
# Default foxglove bridge port
export FOXGLOVE_PORT="${FOXGLOVE_PORT:-8765}"
