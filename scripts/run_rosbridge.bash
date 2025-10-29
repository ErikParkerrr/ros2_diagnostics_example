#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/_env.bash"
exec ros2 run rosbridge_server rosbridge_websocket --port "${ROSBRIDGE_PORT}"