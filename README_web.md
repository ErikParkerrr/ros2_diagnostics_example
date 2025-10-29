Diagnostics web dashboard

What this provides:
- A small web dashboard in `web/index.html` + `web/app.js` that uses roslibjs to subscribe to `/diagnostics` and display colored dots and messages.
- A minimal static server `web/run_web.py` to serve the files.

Prerequisites:
- `rosbridge_server` running and exposing a WebSocket on `ws://localhost:9090` (or adjust the URL).
  For ROS2, install and run `ros2 run rosbridge_server rosbridge_websocket` (or the equivalent package for your distro).
- The diagnostics publisher (e.g., run `diagnostics_sim.py`).

Run steps:
1) Start your ROS2 environment (source your workspace or `/opt/ros/<distro>/setup.bash`).
2) Start rosbridge (example):

   ros2 run rosbridge_server rosbridge_websocket

3) Start the diagnostics publisher:

   python3 diagnostics_sim.py

4) Serve the web UI (from project root):

   python3 web/run_web.py 8000

5) Open your browser at `http://localhost:8000/`. If rosbridge is on a different host/port, add `?ws=ws://host:port` to the URL.

Notes / Next steps:
- For production or more features, consider using a real web framework, add authentication, and add reconnect/error handling in `app.js`.
