#!/bin/bash

# EX188 Mock Exam Grader (Updated for 7 Tasks)
# Backend for the mock exam verification logic.

PASS="\e[32m[PASS]\e[0m"
FAIL="\e[31m[FAIL]\e[0m"
INFO="\e[34m[INFO]\e[0m"
HINT="\e[33m[HINT]\e[0m"

echo -e "\n${INFO} Starting Grading for EX188 Mock Exam..."

# Task 1: Base Image
echo -e "\n${INFO} Checking Task 1: Base Image (alpha-base:v1)..."
if podman inspect localhost:5000/alpha-base:v1 &>/dev/null; then
    USER_ID=$(podman inspect -f '{{.Config.User}}' localhost:5000/alpha-base:v1)
    if [[ "$USER_ID" == "svc-user" || "$USER_ID" == "3000" ]]; then
        echo -e "${PASS} Base image exists and uses correct user (svc-user/3000)."
    else
        echo -e "${FAIL} Base image user is '$USER_ID', expected 'svc-user' or '3000'."
        echo -e "${HINT} Ensure you used 'USER svc-user' in the base Containerfile."
    fi
else
    echo -e "${FAIL} Base image 'localhost:5000/alpha-base:v1' NOT found."
    echo -e "${HINT} Build and tag the base image strictly as 'localhost:5000/alpha-base:v1'."
fi

# Task 2: App Image (with ARG, ENTRYPOINT, CMD)
echo -e "\n${INFO} Checking Task 2: App Image (logistics-app:v1)..."
if podman inspect localhost:5000/logistics-app:v1 &>/dev/null; then
    # Check ENV
    ENV_CHECK=$(podman inspect -f '{{range .Config.Env}}{{println .}}{{end}}' localhost:5000/logistics-app:v1 | grep "APP_MODE=production")
    if [[ -n "$ENV_CHECK" ]]; then
        echo -e "${PASS} Environment variable APP_MODE=production is set."
    else
        echo -e "${FAIL} APP_MODE=production NOT found in image metadata."
        echo -e "${HINT} Add 'ENV APP_MODE=production' to the app Containerfile."
    fi
    
    # Check ENTRYPOINT
    ENTRYPOINT=$(podman inspect -f '{{json .Config.Entrypoint}}' localhost:5000/logistics-app:v1)
    if [[ "$ENTRYPOINT" == *"python3"* ]]; then
        echo -e "${PASS} ENTRYPOINT correctly uses python3."
    else
        echo -e "${FAIL} ENTRYPOINT does not contain python3."
        echo -e "${HINT} Use 'ENTRYPOINT [\"python3\"]' in the Containerfile."
    fi
    
    # Check for ARG/Label
    LABEL=$(podman inspect -f '{{index .Config.Labels "org.opencontainers.image.created"}}' localhost:5000/logistics-app:v1 2>/dev/null)
    if [[ -n "$LABEL" ]]; then
        echo -e "${PASS} Build date label found (ARG used correctly)."
    else
        echo -e "${INFO} Build date label not found (optional ARG check)."
    fi
    
    echo -e "${PASS} App image exists."
else
    echo -e "${FAIL} App image 'localhost:5000/logistics-app:v1' NOT found."
    echo -e "${HINT} Ensure you use the FROM instruction to use your base image."
fi

# Task 3: Registry & Backup
echo -e "\n${INFO} Checking Task 3: Registry & Backup..."
if curl -s http://localhost:5000/v2/_catalog | grep -q "logistics-app"; then
    echo -e "${PASS} Image found in local registry via API."
else
    echo -e "${FAIL} App image NOT found in registry."
    echo -e "${HINT} Use 'podman push --tls-verify=false' to upload your images."
fi

if [[ -f ~/exam-work/logistics-app-backup.tar ]]; then
    echo -e "${PASS} Backup file found at ~/exam-work/logistics-app-backup.tar."
else
    echo -e "${FAIL} Backup file NOT found."
    echo -e "${HINT} Use 'podman save -o ~/exam-work/logistics-app-backup.tar localhost:5000/logistics-app:v1'."
fi

# Task 4: Secrets
echo -e "\n${INFO} Checking Task 4: Secrets Configuration..."
if podman secret ls | grep -q "db-user"; then
    echo -e "${PASS} Secret 'db-user' exists."
else
    echo -e "${FAIL} Secret 'db-user' NOT found."
    echo -e "${HINT} Create with: echo 'logistics_admin' | podman secret create db-user -"
fi

if podman secret ls | grep -q "db-pass"; then
    echo -e "${PASS} Secret 'db-pass' exists."
else
    echo -e "${FAIL} Secret 'db-pass' NOT found."
    echo -e "${HINT} Create with: echo 'SecureP@ss2024' | podman secret create db-pass -"
fi

# Task 5: Deployment
echo -e "\n${INFO} Checking Task 5: Pod 'logistics-pod'..."
if podman pod exists logistics-pod; then
    echo -e "${PASS} Pod logistics-pod exists."
    STATUS=$(podman pod inspect logistics-pod --format "{{.State}}")
    if [[ "$STATUS" == "Running" ]]; then
        echo -e "${PASS} Pod is Running."
    else
        echo -e "${FAIL} Pod status is '$STATUS', expected 'Running'."
    fi
    
    CON_APP=$(podman ps --filter pod=logistics-pod --filter name=app-svc -q)
    CON_SIDE=$(podman ps --filter pod=logistics-pod --filter name=sidecar-logger -q)
    
    if [[ -n "$CON_APP" && -n "$CON_SIDE" ]]; then
        echo -e "${PASS} Both containers (app-svc, sidecar-logger) found in pod."
    else
        echo -e "${FAIL} Missing containers in pod."
        echo -e "${HINT} Ensure you started containers inside the pod using '--pod logistics-pod'."
    fi

    # Volume check
    VOL_CHECK=$(podman inspect app-svc --format '{{range .Mounts}}{{.Name}}{{end}}' | grep "log-vol")
    if [[ -n "$VOL_CHECK" ]]; then
        echo -e "${PASS} Volume log-vol mounted in app-svc."
    else
        echo -e "${FAIL} log-vol NOT mounted in app-svc."
        echo -e "${HINT} Use '-v log-vol:/var/log/app:Z' when starting app-svc."
    fi
    
    # Secrets mount check
    SECRET_CHECK=$(podman inspect app-svc --format '{{json .HostConfig.Secrets}}' 2>/dev/null)
    if [[ "$SECRET_CHECK" == *"db-user"* ]] || [[ "$SECRET_CHECK" == *"db-pass"* ]]; then
        echo -e "${PASS} Secrets mounted in app-svc."
    else
        echo -e "${FAIL} Secrets NOT mounted in app-svc."
        echo -e "${HINT} Use '--secret db-user --secret db-pass' when starting app-svc."
    fi
else
    echo -e "${FAIL} Pod logistics-pod NOT found."
    echo -e "${HINT} Create the pod with '-p 8888:8080' and '--name logistics-pod'."
fi

# Task 6: Systemd
echo -e "\n${INFO} Checking Task 6: Systemd Service..."
if systemctl --user is-active --quiet pod-logistics-pod.service; then
    echo -e "${PASS} Service pod-logistics-pod is ACTIVE."
    
    # Check for --new flag indirectly by checking unit file content
    UNIT_PATH=$(systemctl --user show -p FragmentPath pod-logistics-pod.service | cut -d= -f2)
    if grep -q "podman pod create" "$UNIT_PATH" 2>/dev/null; then
         echo -e "${PASS} Service appears to use --new logic (pod creation detected)."
    else
         echo -e "${INFO} Could not verify --new flag (check manually if needed)."
    fi
else
    echo -e "${FAIL} Service pod-logistics-pod is NOT active."
    echo -e "${HINT} Ensure you copied files to ~/.config/systemd/user/ and ran 'systemctl --user enable --now ...'."
fi

# Task 7: Network Isolation
echo -e "\n${INFO} Checking Task 7: Network Isolation..."
if podman network exists secure-net; then
    echo -e "${PASS} Network 'secure-net' exists."
else
    echo -e "${FAIL} Network 'secure-net' NOT found."
    echo -e "${HINT} Create with: podman network create secure-net"
fi

if podman inspect internal-tool &>/dev/null; then
    NET=$(podman inspect internal-tool --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}')
    if [[ "$NET" == "secure-net" ]]; then
        echo -e "${PASS} Container 'internal-tool' is on 'secure-net' network."
    else
        echo -e "${FAIL} 'internal-tool' is on '$NET', expected 'secure-net'."
    fi
else
    echo -e "${FAIL} Container 'internal-tool' NOT found."
    echo -e "${HINT} Run with: podman run -d --name internal-tool --net secure-net ubi9/ubi sleep infinity"
fi

echo -e "\n${INFO} Grading Complete."
