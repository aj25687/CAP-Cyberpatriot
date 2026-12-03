#!/bin/bash
# Service Hardening Helper

echo "=== Service Hardening Helper ==="

# List all running services
systemctl list-units --type=service --state=active

# List enabled services at boot using native flag
systemctl list-unit-files --type=service --state=enabled

echo "Please disable and stop any unwanted or insecure services (e.g., systemctl disable --now service_name)."
read -p "Once you have done that, please press enter to continue: "
