#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
VENDOR_DIR="$REPO_ROOT/web/vendor"
mkdir -p "$VENDOR_DIR"

fetch() {
  local url="$1" out="$2"
  echo "+ downloading $url -> $out"
  curl -fsSL "$url" -o "$out"
}

# roslibjs current build
fetch "https://static.robotwebtools.org/roslibjs/current/roslib.min.js" "$VENDOR_DIR/roslib.min.js"
# Chart.js UMD build
fetch "https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js" "$VENDOR_DIR/chart.umd.min.js"

echo "Vendor assets downloaded to $VENDOR_DIR"
