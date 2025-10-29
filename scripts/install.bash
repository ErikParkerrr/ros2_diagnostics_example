#!/usr/bin/env bash
# Install all dependencies to run this repo and optional Cockpit + cockpit-ros2-diagnostics
# Tested on Ubuntu with ROS 2 Humble
set -euo pipefail

need_sudo() {
  if [ "${EUID:-$(id -u)}" -ne 0 ]; then echo "sudo -E"; else echo ""; fi
}

run() {
  echo "+ $*"; "$@"
}

APT="$(need_sudo) apt"
APTGET="$(need_sudo) apt-get"

# Detect ROS distro (default to humble); allow override by env
ROS_DISTRO_NAME="${ROS_DISTRO:-humble}"

# Refresh apt index
run $APTGET update

# Base utilities
run $APTGET install -y --no-install-recommends \
  curl ca-certificates gnupg lsb-release software-properties-common \
  screen iputils-ping

# GUI libs for the Python dashboard
run $APTGET install -y --no-install-recommends \
  python3-tk python3-matplotlib

# ROS 2 runtime tools needed by this repo
run $APTGET install -y --no-install-recommends \
  ros-${ROS_DISTRO_NAME}-diagnostic-aggregator \
  ros-${ROS_DISTRO_NAME}-rqt-robot-monitor \
  ros-${ROS_DISTRO_NAME}-rosbridge-server \
  ros-${ROS_DISTRO_NAME}-foxglove-bridge

# Optional: Cockpit + cockpit-ros2-diagnostics (Clearpath package repo)
# You can skip this block by exporting INSTALL_COCKPIT=0
INSTALL_COCKPIT="${INSTALL_COCKPIT:-1}"
if [ "$INSTALL_COCKPIT" = "1" ]; then
  echo "==> Setting up Cockpit and cockpit-ros2-diagnostics (optional)"
  # Cockpit (Ubuntu has a native package)
  run $APTGET install -y --no-install-recommends cockpit

  # Add Clearpath Robotics package server for cockpit-ros2-diagnostics
  # Note: apt-key is deprecated but still works; we keep it minimal here.
  if ! grep -q "packages.clearpathrobotics.com" /etc/apt/sources.list /etc/apt/sources.list.d/*.list 2>/dev/null; then
    run bash -lc "wget -qO- https://packages.clearpathrobotics.com/public.key | $(need_sudo) apt-key add -"
    DIST_CODENAME="$(lsb_release -cs)"
    echo "deb https://packages.clearpathrobotics.com/stable/ubuntu ${DIST_CODENAME} main" | $(need_sudo) tee /etc/apt/sources.list.d/clearpath-latest.list >/dev/null
    run $APTGET update
  fi

  # Install Cockpit Diagnostics plugin and enable cockpit service
  run $APTGET install -y --no-install-recommends cockpit-ros2-diagnostics

  # Allow unencrypted HTTP (required per upstream README for ws connections)
  $(need_sudo) mkdir -p /etc/cockpit
  printf "[WebService]\nAllowUnencrypted=true\n" | $(need_sudo) tee /etc/cockpit/cockpit.conf >/dev/null
  $(need_sudo) systemctl enable --now cockpit.socket || true

  echo "Cockpit will be accessible at: http://<this-host>:9090"
fi

cat <<EOF

Install complete.
Key packages installed:
- ROS 2 (${ROS_DISTRO_NAME}) packages: diagnostic-aggregator, rqt-robot-monitor, rosbridge-server, foxglove-bridge
- System: screen, iputils-ping
- Python GUI: python3-tk, python3-matplotlib
- (Optional) Cockpit + cockpit-ros2-diagnostics; cockpit running on http://<host>:9090

Next steps:
- Ensure your ROS environment is sourced before running scripts.
- Use scripts/run_all_screen.bash to launch everything in GNU screen.
EOF
