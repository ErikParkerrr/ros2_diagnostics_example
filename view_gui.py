#!/usr/bin/env python3
import rclpy
from rclpy.node import Node
from diagnostic_msgs.msg import DiagnosticArray
import tkinter as tk
from tkinter import ttk
from collections import defaultdict, deque
import matplotlib.pyplot as plt


class DiagnosticsGUI(Node):
    def __init__(self):
        super().__init__('diagnostics_gui')

        # ROS2 subscription
        self.subscription = self.create_subscription(
            DiagnosticArray, '/diagnostics', self.callback, 10
        )

        # Data storage
        self.statuses = {}
        self.history = defaultdict(lambda: deque(maxlen=50))
        self.timestamps = deque(maxlen=50)

        # === Tkinter GUI setup ===
        self.root = tk.Tk()
        self.root.title("Diagnostics Dashboard")
        self.root.geometry("400x400")

        ttk.Label(self.root, text="System Diagnostics", font=("Helvetica", 16, "bold")).pack(pady=10)
        self.canvas = tk.Canvas(self.root)
        self.canvas.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        self.items = {}  # name → (dot_id, text_id)

        # === Matplotlib live plot ===
        plt.ion()
        self.fig, self.ax = plt.subplots(figsize=(7, 4))
        self.fig.canvas.manager.set_window_title("Diagnostics Plot")
        self.fig.show()

    # We'll poll ROS and update the GUI/plot from the Tk main loop in run()
    # (rclpy timers won't fire unless rclpy.spin()/spin_once is called).

    # --- ROS callback ---
    def callback(self, msg):
        t = msg.header.stamp.sec + msg.header.stamp.nanosec * 1e-9
        self.timestamps.append(t)
        for s in msg.status:
            self.statuses[s.name] = s
            self.history[s.name].append(s.level)

    # --- Dashboard update ---
    def draw_or_update_status(self, name, level, message, y_offset):
        # Use vivid hex colors to avoid theme-dependent rendering
        # 0=OK (green), 1=WARN (yellow), 2=ERROR (red), else gray
        color = {0: "#2ecc71", 1: "#f1c40f", 2: "#e74c3c"}.get(level, "#95a5a6")
        dot_size = 20
        x_dot = 30
        y_dot = y_offset

        if name not in self.items:
            dot_id = self.canvas.create_oval(
                x_dot, y_dot, x_dot + dot_size, y_dot + dot_size,
                fill=color, outline=color, width=1
            )
            text_id = self.canvas.create_text(
                x_dot + 60, y_dot + dot_size / 2,
                anchor="w", font=("Helvetica", 12),
                text=f"{name}: {message}"
            )
            self.items[name] = (dot_id, text_id)
        else:
            dot_id, text_id = self.items[name]
            self.canvas.itemconfig(dot_id, fill=color)
            self.canvas.itemconfig(text_id, text=f"{name}: {message}")

    def update_gui(self):
        """Update or refresh dashboard elements without erasing them."""
        y = 20
        current_names = set(self.statuses.keys())
        drawn_names = set(self.items.keys())

        # Update or add new statuses
        for name, status in sorted(self.statuses.items()):
            # build a richer display message including KeyValue pairs
            extra = ''
            try:
                if getattr(status, 'values', None):
                    pairs = []
                    for kv in status.values:
                        # some KeyValue entries might be empty
                        if getattr(kv, 'key', None):
                            pairs.append(f"{kv.key}: {kv.value}")
                    if pairs:
                        extra = ' (' + ', '.join(pairs) + ')'
            except Exception:
                extra = ''

            display_message = (status.message or '') + extra
            self.draw_or_update_status(name, status.level, display_message, y)
            y += 50

        # Remove stale items
        for name in drawn_names - current_names:
            dot_id, text_id = self.items.pop(name)
            self.canvas.delete(dot_id)
            self.canvas.delete(text_id)

        self.root.update_idletasks()
        self.root.update()

    # --- Plot update ---
    def update_plot(self):
        self.ax.clear()
        for name, levels in self.history.items():
            self.ax.plot(range(len(levels)), levels, label=name)
        self.ax.set_ylim(-0.5, 2.5)
        self.ax.set_yticks([0, 1, 2])
        self.ax.set_yticklabels(["OK", "WARN", "ERROR"])
        self.ax.legend(loc='upper right')
        self.ax.set_title("Diagnostic Status Levels Over Time")
        self.ax.set_xlabel("Time Steps")
        self.ax.set_ylabel("Status Level")
        self.fig.tight_layout()
        self.fig.canvas.draw()
        self.fig.canvas.flush_events()

    # --- Allow ROS spinning without blocking Tkinter ---
    def spin_once(self):
        rclpy.spin_once(self, timeout_sec=0.01)

    def run(self):
        import time

        last_plot = 0.0
        plot_interval = 1.0
        gui_interval = 0.1

        while rclpy.ok():
            try:
                # Poll ROS once (allow callbacks to run)
                rclpy.spin_once(self, timeout_sec=0.01)

                # Update the Tkinter GUI
                self.root.update_idletasks()
                self.root.update()

                # Update dashboard elements (colored dots and text)
                try:
                    self.update_gui()
                except Exception:
                    pass

                # Update plot at a lower rate to avoid high CPU
                now = time.time()
                if now - last_plot >= plot_interval:
                    try:
                        self.update_plot()
                    except Exception:
                        pass
                    last_plot = now

                # small sleep to yield
                time.sleep(gui_interval)
            except tk.TclError:
                break  # user closed window


def main():
    rclpy.init()
    node = DiagnosticsGUI()
    try:
        node.run()
    except KeyboardInterrupt:
        pass
    finally:
        node.destroy_node()
        rclpy.shutdown()
        plt.close('all')


if __name__ == '__main__':
    main()
