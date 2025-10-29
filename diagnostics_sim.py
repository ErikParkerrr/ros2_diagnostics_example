#!/usr/bin/env python3
import random
import subprocess
import time
from datetime import datetime

import rclpy
from rclpy.node import Node
from diagnostic_msgs.msg import DiagnosticStatus, DiagnosticArray, KeyValue


class DiagnosticsSimulator(Node):
    def __init__(self):
        super().__init__('diagnostics_sim')
        self.publisher_ = self.create_publisher(DiagnosticArray, '/diagnostics', 10)
        self.timer = self.create_timer(1.0, self.publish_diagnostics)  # 1Hz

        self.last_ping_success = True
        self.last_ping_time = datetime.now()

    def ping_host(self, host="8.8.8.8"):
        try:
            result = subprocess.run(
                ["ping", "-c", "1", "-W", "1", host],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL
            )
            return result.returncode == 0
        except Exception:
            return False
            
    def make_status(self, name, message, level, values=None):
        s = DiagnosticStatus()
        s.name = name
        s.message = message
        s.level = level  # 0=OK, 1=Warn, 2=Error
        s.hardware_id = "SimRobot"
        s.values = [KeyValue(key=k, value=v) for k, v in (values or {}).items()]
        return s


    def simulate_motor(self, name):
        fail_chance = 0.1
        if random.random() < fail_chance:
            return self.make_status(name, "Motor Stalled", DiagnosticStatus.ERROR,
                                    {"Temperature": f"{random.randint(60,90)}C"})
        else:
            return self.make_status(name, "Running OK", DiagnosticStatus.OK,
                                    {"Temperature": f"{random.randint(30,50)}C"})

    def simulate_sensor(self, name):
        fail_chance = 0.05
        if random.random() < fail_chance:
            return self.make_status(name, "Sensor Timeout", DiagnosticStatus.WARN)
        else:
            return self.make_status(name, "Sensor Active", DiagnosticStatus.OK,
                                    {"Data rate": f"{random.uniform(9.5, 10.5):.1f}Hz"})

    def simulate_network(self):
        ping_success = self.ping_host()
        if not ping_success:
            return self.make_status("Network", "Ping Failed", DiagnosticStatus.ERROR,
                                    {"Last Ping": str(self.last_ping_time)})
        else:
            self.last_ping_time = datetime.now()
            return self.make_status("Network", "Ping OK", DiagnosticStatus.OK,
                                    {"Last Ping": str(self.last_ping_time)})

    def publish_diagnostics(self):
        msg = DiagnosticArray()
        msg.header.stamp = self.get_clock().now().to_msg()
        msg.status = [
            self.simulate_motor("motor_left"),
            self.simulate_motor("motor_right"),
            self.simulate_sensor("imu"),
            self.simulate_sensor("lidar"),
            self.simulate_network()
        ]
        self.publisher_.publish(msg)
        self.get_logger().info("Published simulated diagnostics.")


def main():
    rclpy.init()
    node = DiagnosticsSimulator()
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        node.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()
