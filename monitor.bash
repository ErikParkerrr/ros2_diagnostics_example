#!/usr/bin/env bash
set -euo pipefail

# Try to source ROS env (temporarily disable nounset to avoid unbound variables in upstream scripts)
__HAD_NOUNSET=0
if set -o | grep -qE '^nounset\s+on$'; then
	__HAD_NOUNSET=1
	set +u
fi

if [ -n "${ROS_DISTRO:-}" ] && [ -f "/opt/ros/${ROS_DISTRO}/setup.bash" ]; then
	source "/opt/ros/${ROS_DISTRO}/setup.bash"
elif [ -f "/opt/ros/humble/setup.bash" ]; then
	source /opt/ros/humble/setup.bash
fi

if [ "${__HAD_NOUNSET}" = "1" ]; then
	set -u
fi
unset __HAD_NOUNSET

exec ros2 run rqt_robot_monitor rqt_robot_monitor

