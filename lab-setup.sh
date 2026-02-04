#!/bin/bash

# EX188 Lab Setup Script
# This script prepares the environment for the practice exercises.

echo "Setting up EX188 Practice Lab Environment..."

# 1. Pull common images to save time during exercises
IMAGES=(
    "registry.access.redhat.com/ubi9/ubi:latest"
    "registry.access.redhat.com/ubi9/ubi-minimal:latest"
    "docker.io/library/httpd:2.4"
    "docker.io/library/nginx:latest"
    "docker.io/library/python:3.9-slim"
    "quay.io/libpod/alpine:latest"
)

echo "Pulling necessary images..."
for img in "${IMAGES[@]}"; do
    echo "Pulling $img..."
    podman pull "$img"
done

# 2. Create local registry (if not already running) for image push exercises
if ! podman ps -a --format "{{.Names}}" | grep -q "local-registry"; then
    echo "Starting local registry on port 5000..."
    podman run -d -p 5000:5000 --name local-registry docker.io/library/registry:2
else
    echo "Local registry already exists."
    if ! podman ps --format "{{.Names}}" | grep -q "local-registry"; then
        echo "Starting existing local registry..."
        podman start local-registry
    else
        echo "Local registry is running."
    fi
fi

# 3. Create dummy directories for bind mount exercises
echo "Creating dummy directories for storage exercises..."
mkdir -p $HOME/ex188-data/html
mkdir -p $HOME/ex188-data/mysql
echo "Welcome to EX188 Practice" > $HOME/ex188-data/html/index.html

# 4. Clean up any previous lab containers (optional, asking user)
read -p "Do you want to remove all existing non-registry containers to start fresh? (y/n): " confirm
if [[ $confirm == [yY] || $confirm == [yY][eE][sS] ]]; then
    echo "Removing all containers except local-registry..."
    podman ps -aq --filter 'name!=local-registry' | xargs -r podman rm -f
    echo "Clean up complete."
fi

echo "Setup complete! You are ready to start the exercises."
echo "Please verify that the local registry is accessible: localhost:5000"
