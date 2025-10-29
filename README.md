Disclaimer: this is 100% vibe coded and mostly untested.

# ROS 2 Diagnostics Example (Humble)

This project simulates and visualizes ROS 2 diagnostics and includes ready-to-run scripts for:

- Simulated diagnostics publisher (`diagnostics_sim.py`)
- Desktop GUI dashboard (`view_gui.py`)
- ROS 2 diagnostic aggregator (using `aggregator.yaml`)
- rqt robot monitor
- Web dashboard (roslibjs + rosbridge)
- Foxglove bridge (for Cockpit integration)
- Cockpit + cockpit-ros2-diagnostics (optional, installed alongside)

Everything can be launched in named GNU screen windows via a single script.

## Quick start

1) Install dependencies (Ubuntu + ROS 2 Humble):

```bash
./scripts/install.bash
```
````markdown
# ROS 2 Diagnostics Example (Humble)

This project simulates and visualizes ROS 2 diagnostics and includes ready-to-run scripts for:

- Simulated diagnostics publisher (`diagnostics_sim.py`)
- Desktop GUI dashboard (`view_gui.py`)
- ROS 2 diagnostic aggregator (using `aggregator.yaml`)
- rqt robot monitor
- Web dashboard (roslibjs + rosbridge)
- Foxglove bridge (for Cockpit integration)
- Cockpit + cockpit-ros2-diagnostics (optional, installed alongside)

Everything can be launched in named GNU screen windows via a single script.

## Quick start

1) Install dependencies (Ubuntu + ROS 2 Humble):

```bash
./scripts/install.bash
```

2) Run everything in GNU screen (detached session with tabs):

```bash
./scripts/run_all_screen.bash
```

What this starts:
- diagnostics_sim (publisher)
- diagnostic_aggregator (with `aggregator.yaml`)
- rqt_robot_monitor
- rosbridge websocket server (port 9090)
- foxglove bridge (port 8765)
- static web server for `web/` (port 8000)
- GUI dashboard (will warn if DISPLAY is unset)

Tips:
- Inside screen: Ctrl-a w shows windows; Ctrl-a n/p to navigate; Ctrl-a d to detach.
- To reattach later: `screen -r ros2diag`.

## Individual run scripts

All scripts live in `scripts/` and automatically source your ROS 2 environment:

- `scripts/run_sim.bash` — publishes `/diagnostics` at ~1 Hz.
- `scripts/run_aggregator.bash` — runs `diagnostic_aggregator` with `aggregator.yaml`.
- `scripts/run_rqt_monitor.bash` — runs `rqt_robot_monitor`.
- `scripts/run_rosbridge.bash` — runs `rosbridge_websocket` (default port 9090, override with `ROSBRIDGE_PORT`).
- `scripts/run_foxglove_bridge.bash` — runs `foxglove_bridge` (default port 8765, override with `FOXGLOVE_PORT`).
- `scripts/run_web.bash` — serves `web/` via a tiny Python server (default port 8000, override with `DIAG_WEB_PORT`).
- `scripts/run_gui.bash` — runs the Tkinter+matplotlib GUI (uses `MPLBACKEND=TkAgg`).

You can export environment variables before running to tweak ports:

```bash
export DIAG_WEB_PORT=8080 ROSBRIDGE_PORT=9091 FOXGLOVE_PORT=8766
./scripts/run_all_screen.bash
```

## Install details

`scripts/install.bash` installs:
- ROS 2 Humble packages: `diagnostic-aggregator`, `rqt-robot-monitor`, `rosbridge-server`, `foxglove-bridge`
- System tools: `screen`, `iputils-ping`
- Python GUI: `python3-tk`, `python3-matplotlib`
- Optional: Cockpit + `cockpit-ros2-diagnostics` from Clearpath, enables Cockpit on http://<host>:9090 and configures `AllowUnencrypted=true` (needed for ws connections)

You can skip Cockpit installs by setting `INSTALL_COCKPIT=0` prior to running the installer.

## Cockpit + cockpit-ros2-diagnostics

This repo can run alongside Clearpath's [cockpit-ros2-diagnostics](https://github.com/clearpathrobotics/cockpit-ros2-diagnostics):

- Installer will (optionally) set up Cockpit and install `cockpit-ros2-diagnostics` from Clearpath’s apt repository.
- It also enables Cockpit and configures `/etc/cockpit/cockpit.conf` with `AllowUnencrypted=true`.
- Start the Foxglove bridge (our `run_foxglove_bridge.bash` does this on port 8765 as required):

```bash
./scripts/run_foxglove_bridge.bash
```

- Access Cockpit in a browser: `http://<host>:9090` → ROS 2 Diagnostics tab.

Note: If you prefer building the Cockpit plugin from source, follow the upstream README; `make devel-install` links the built `dist/` into your user’s Cockpit dir.

## Web dashboard

The web UI in `web/` uses roslibjs over rosbridge:

1) Start rosbridge:

```bash
./scripts/run_rosbridge.bash
```

2) Start the publisher (if not already running):

```bash
./scripts/run_sim.bash
```

3) Serve the web UI and open the browser:

```bash
./scripts/run_web.bash
# Open http://localhost:8000
```

Change rosbridge address by appending `?ws=ws://host:port` to the URL.

If you only see the page header and the connection line doesn’t update:
- Ensure JavaScript libraries are available. If the machine is offline, download vendor copies once:

```bash
./scripts/download_web_vendor.bash
```

Then reload the page. The app now prefers local `web/vendor/*.js` before using CDNs.

## Files of interest

- `diagnostics_sim.py` — publishes `diagnostic_msgs/DiagnosticArray` with example components (IMU, lidar, motors, network ping).
- `view_gui.py` — Tkinter GUI showing colored status and a Matplotlib trend plot.
- `aggregator.yaml` — config for `diagnostic_aggregator` groupings.
- `web/` — simple static web dashboard (index.html, app.js, run_web.py).
- `monitor.bash` — quick launcher for `rqt_robot_monitor` (now sources ROS env).

## Troubleshooting

- GUI doesn’t appear: ensure a display (`echo $DISPLAY`), set `MPLBACKEND=TkAgg`, or run outside screen.
- Topics missing: verify `ros2 topic list` contains `/diagnostics`. Start `run_sim.bash` first.
- Ports in use: change with `DIAG_WEB_PORT`, `ROSBRIDGE_PORT`, `FOXGLOVE_PORT`.
- Cockpit access: service should be enabled by the installer. If not: `sudo systemctl enable --now cockpit.socket`.
 - Web server "Address already in use": Either a previous instance is running or another service uses that port. Our web server now auto-falls forward to the next free port; check the screen "info" tab or the web window log for the actual bound port. You can also set `DIAG_WEB_PORT` before launching.

## Security notes

rosbridge and Cockpit over HTTP are intended for trusted networks only. For production, consider TLS termination, auth, and firewall rules.

---

If you want enhancements (e.g., historization, alerts, auth, or containerization), open an issue and describe the target environment.
````
