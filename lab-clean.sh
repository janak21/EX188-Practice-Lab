#!/bin/bash

# EX188 Lab Cleanup Script (Robust Version)
# Removes all containers, pods, volumes, networks, and secrets created during exercises.
# Targetedly removes built images while preserving base images.

echo "=========================================="
echo "      EX188 Lab Nuclear Cleanup           "
echo "=========================================="

# 1. Disable and stop systemd user services
echo "[1/7] Cleaning up systemd user services..."
SERVICES=$(systemctl --user list-unit-files | grep -E "container-|pod-" | awk '{print $1}')
for svc in $SERVICES; do
    echo "  - Stopping and disabling $svc"
    systemctl --user disable --now "$svc" 2>/dev/null
    rm -f "$HOME/.config/systemd/user/$svc"
done
systemctl --user daemon-reload

# 2. Remove Pods (Force removal handles containers inside)
echo "[2/7] Removing all Podman pods..."
podman pod rm -af 2>/dev/null || echo "  - No pods found."

# 3. Remove All Containers
echo "[3/7] Removing all containers..."
podman rm -af 2>/dev/null || echo "  - No containers found."

# 4. Remove Volumes
echo "[4/7] Removing all volumes..."
podman volume rm -af 2>/dev/null || echo "  - No volumes found."

# 5. Remove Custom Networks
echo "[5/7] Removing custom networks..."
# List networks, exclude default 'podman' and 'bridge', and remove the rest
NETWORKS=$(podman network ls --format "{{.Name}}" | grep -vE "^podman$|^bridge$")
if [[ -z "$NETWORKS" ]]; then
    echo "  - No custom networks found."
else
    for net in $NETWORKS; do
        echo "  - Removing network: $net"
        podman network rm -f "$net" 2>/dev/null
    done
fi

# 6. Remove Secrets
echo "[6/7] Removing all Podman secrets..."
podman secret ls -q | xargs -r podman secret rm 2>/dev/null || echo "  - No secrets found."

# 7. Targeted Image Cleanup (Built images only)
echo "[7/7] Cleaning up built images..."
BUILT_IMAGES=$(podman images --format "{{.Repository}}:{{.Tag}}" | grep -E "localhost:5000|arg-test|ep-test|imported-image|alpha-base|logistics-app|my-custom-app")
if [[ -z "$BUILT_IMAGES" ]]; then
    echo "  - No built images found."
else
    for img in $BUILT_IMAGES; do
        echo "  - Removing built image: $img"
        podman rmi -f "$img" 2>/dev/null
    done
fi
# Optional: also clean up untagged/dangling images
podman image prune -f &>/dev/null

# 8. Host-side Cleanup (Directories and Files)
echo "Cleaning up host-side lab artifacts..."
LAB_DIRS=(
    "$HOME/ex188-data"
    "$HOME/exam-work"
    "$HOME/arg-demo"
    "$HOME/entrypoint-demo"
    "custom-app"
    "build-context"
)
for dir in "${LAB_DIRS[@]}"; do
    if [[ -d "$dir" ]]; then
        echo "  - Removing directory: $dir"
        rm -rf "$dir"
    fi
done

LAB_FILES=(
    "local.txt"
    "httpd.conf"
    "web-pod.yaml"
    "web-pod.yaml.bak"
)
for file in "${LAB_FILES[@]}"; do
    if [[ -f "$file" ]]; then
        echo "  - Removing file: $file"
        rm -f "$file"
    fi
done

# Clear tmp lab files
rm -f /tmp/my-image.tar /tmp/container-fs.tar /tmp/api-key.txt 2>/dev/null

echo "=========================================="
echo "Cleanup Complete! Environment is fresh."
echo "Base images were preserved to save time."
echo "=========================================="
podman ps -a
podman pod ps
