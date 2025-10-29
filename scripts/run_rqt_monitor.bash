#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/_env.bash"
exec ros2 run rqt_robot_monitor rqt_robot_monitor