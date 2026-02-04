#!/bin/bash

# EX188 Mock Exam Grader
# Run this script to assess your work.

PASS="\e[32m[PASS]\e[0m"
FAIL="\e[31m[FAIL]\e[0m"
INFO="\e[34m[INFO]\e[0m"

echo -e "${INFO} Starting Grading for EX188 Mock Exam..."

# Grading Task 1: Base Image
echo -e "\n${INFO} Checking Task 1: Base Image (alpha-base:v1)..."
if podman inspect localhost:5000/alpha-base:v1 &>/dev/null; then
    USER=$(podman inspect -f '{{.Config.User}}' localhost:5000/alpha-base:v1)
    if [[ "$USER" == "3000" || "$USER" == "svc-user" ]]; then
         echo -e "${PASS} Base image exists and uses correct user ($USER)."
    else
         echo -e "${FAIL} Base image user is incorrect. Expected 3000 or svc-user, found: $USER"
    fi
else
    echo -e "${FAIL} Image localhost:5000/alpha-base:v1 not found."
fi

# Grading Task 2: App Image
echo -e "\n${INFO} Checking Task 2: App Image (logistics-app:v1)..."
if podman inspect localhost:5000/logistics-app:v1 &>/dev/null; then
    CMD=$(podman inspect -f '{{.Config.Cmd}}' localhost:5000/logistics-app:v1)
    ENV=$(podman inspect -f '{{.Config.Env}}' localhost:5000/logistics-app:v1)
    
    if [[ "$ENV" == *"APP_MODE=production"* ]]; then
        echo -e "${PASS} Environment variable APP_MODE is set."
    else
        echo -e "${FAIL} APP_MODE environment variable missing."
    fi
    
    # Check inheritance simply by checking config history or just trusting existence if functionality works
    echo -e "${PASS} App image exists."
else
    echo -e "${FAIL} Image localhost:5000/logistics-app:v1 not found."
fi

# Grading Task 3: Registry (Implicitly checked by inspection above, adding explicit curl check)
echo -e "\n${INFO} Checking Task 3: Registry Availability..."
if curl -s -k https://localhost:5000/v2/logistics-app/tags/list | grep -q "v1"; then
     echo -e "${PASS} Image found in local registry via API."
elif curl -s http://localhost:5000/v2/logistics-app/tags/list | grep -q "v1"; then
     echo -e "${PASS} Image found in local registry via API."
else
     echo -e "${FAIL} Image NOT found in local registry (did you push it?)."
fi

# Grading Task 4: Pod Deployment
echo -e "\n${INFO} Checking Task 4: Pod 'logistics-pod'..."
if podman pod exists logistics-pod; then
    echo -e "${PASS} Pod logistics-pod exists."
    
    # Check status
    STATUS=$(podman pod inspect logistics-pod --format "{{.State}}")
    if [[ "$STATUS" == "Running" ]]; then
        echo -e "${PASS} Pod is Running."
    else
        echo -e "${FAIL} Pod is NOT Running (Status: $STATUS)."
    fi

    # Check Containers
    if podman ps --filter pod=logistics-pod --format "{{.Names}}" | grep -q "app-svc" && \
       podman ps --filter pod=logistics-pod --format "{{.Names}}" | grep -q "sidecar-logger"; then
       echo -e "${PASS} Both containers (app-svc, sidecar-logger) found in pod."
    else
       echo -e "${FAIL} Missing required containers in pod."
    fi

    # Check Storage
    MOUNTS=$(podman inspect app-svc --format '{{json .Mounts}}')
    if [[ "$MOUNTS" == *"log-vol"* && "$MOUNTS" == *"/var/log/app"* ]]; then
         echo -e "${PASS} Volume log-vol mounted in app-svc."
    else
         echo -e "${FAIL} Volume log-vol incorrect in app-svc."
    fi

else
    echo -e "${FAIL} Pod logistics-pod NOT found."
fi

# Grading Task 5: Systemd
echo -e "\n${INFO} Checking Task 5: Systemd Service..."
if systemctl --user is-active --quiet pod-logistics-pod.service; then
    echo -e "${PASS} Service pod-logistics-pod is ACTIVE."
    
    # Check for --new flag indirectly by checking unit file content
    UNIT_PATH=$(systemctl --user show -p FragmentPath pod-logistics-pod.service | cut -d= -f2)
    if grep -q "podman pod create" "$UNIT_PATH"; then
         echo -e "${PASS} Service appears to use --new logic (pod creation detected)."
    else
         echo -e "${FAIL} Service does NOT appear to use --new (missing pod create logic in unit)."
    fi
else
    echo -e "${FAIL} Service pod-logistics-pod is NOT active."
fi

echo -e "\n${INFO} Grading Complete."
