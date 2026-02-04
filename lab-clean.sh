#!/bin/bash

# EX188 Lab Cleanup Script
# Removes all containers, pods, volumes, and networks created during exercises.
# DOES NOT remove images (as requested).

echo "Starting EX188 Lab Cleanup..."

# 1. Disable and stop systemd services
echo "Stopping systemd user services..."
systemctl --user disable --now container-logistics-pod.service 2>/dev/null
systemctl --user disable --now pod-logistics-pod.service 2>/dev/null
systemctl --user disable --now container-auto-web.service 2>/dev/null
systemctl --user disable --now container-data-processor.service 2>/dev/null

# 2. Remove Pods (Force removal handles the containers inside)
echo "Removing Pods..."
PODS=("logistics-pod" "web-pod" "finance-pod" "service-pod")
for pod in "${PODS[@]}"; do
    podman pod rm -f "$pod" 2>/dev/null
done

# 3. Remove Containers (Individual ones not in pods or cleanup leftovers)
echo "Removing Containers..."
CONTAINERS=(
    "my-web" "my-env" "persistent-web" "db-test" "db-verify"
    "web-port" "container-a" "container-b" "net-host"
    "auto-web" "log-analyzer" "config-loader" "mysql-db" "web-admin"
    "data-processor" "web-1" "web-2" "limited-con" "internal-tool"
)
podman rm -f "${CONTAINERS[@]}" 2>/dev/null

# Clean up any "Exited" containers loosely matching our patterns to be safe
# (Be careful not to delete user's other work, strictly targeted above is safer, 
# but we can do a broad filter for specific image names if we wanted).

# 4. Remove Volumes
echo "Removing Volumes..."
VOLUMES=("log-vol" "my-db-data" "pod-data" "mysql-data" "shared-logs")
for vol in "${VOLUMES[@]}"; do
    podman volume rm -f "$vol" 2>/dev/null
done

# 5. Remove Networks
echo "Removing Networks..."
NETWORKS=("ex188-net" "secure-net" "exam-net")
for net in "${NETWORKS[@]}"; do
    podman network rm -f "$net" 2>/dev/null
done

# 6. Remove Dummy Directories/Files created
# echo "Removing temp directories..."
# rm -rf ~/ex188-data ~/exam-work ~/exam-results

echo "Cleanup Complete!"
echo "Images and the local registry were preserved."
podman ps -a
