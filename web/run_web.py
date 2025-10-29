#!/usr/bin/env python3
"""Simple file server to serve the web dashboard.
Usage:
  python3 web/run_web.py [port]
Environment:
  DIAG_WEB_PORT: default port if CLI arg is not provided.
If the requested port is busy, this will try the next few ports automatically.
"""
import http.server
import socketserver
import os
import sys
import errno

def parse_port():
    # CLI arg > env var > default 8000
    if len(sys.argv) > 1:
        try:
            return int(sys.argv[1])
        except ValueError:
            pass
    env_port = os.environ.get("DIAG_WEB_PORT")
    if env_port and env_port.isdigit():
        return int(env_port)
    return 8000

def bind_server(port, max_tries=10):
    for p in range(port, port + max_tries):
        try:
            httpd = socketserver.TCPServer(("", p), QuietHandler)
            return httpd, p
        except OSError as e:
            if e.errno == errno.EADDRINUSE:
                continue
            raise
    raise OSError(errno.EADDRINUSE, f"No free port in range {port}-{port+max_tries-1}")

PORT = parse_port()
WEB_DIR = os.path.join(os.path.dirname(__file__))

os.chdir(WEB_DIR)

class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, format, *args):
        pass

httpd, bound_port = bind_server(PORT, max_tries=20)
host = os.environ.get('HOST', 'localhost')
print(f"Serving {WEB_DIR} at http://{host}:{bound_port}/ (requested {PORT})")
try:
    httpd.serve_forever()
except KeyboardInterrupt:
    print('\nStopping server')
