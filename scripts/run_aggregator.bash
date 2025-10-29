#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/_env.bash"
cd "$REPO_ROOT"
exec ros2 run diagnostic_aggregator aggregator_node --ros-args --params-file "$REPO_ROOT/aggregator.yaml"