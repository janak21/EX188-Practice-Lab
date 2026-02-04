#!/bin/bash

# EX188 Lab Grader
# Centralized script to verify Exercise 01-07 and the Mock Exam.

PASS="\e[32m[PASS]\e[0m"
FAIL="\e[31m[FAIL]\e[0m"
INFO="\e[34m[INFO]\e[0m"
HINT="\e[33m[HINT]\e[0m"

grade_ex01() {
    echo -e "\n${INFO} Grading Exercise 01: Container Basics..."
    # 1. my-web container
    if podman inspect my-web &>/dev/null; then
        echo -e "${PASS} Container 'my-web' exists."
        if podman exec my-web ls /tmp/hello.txt &>/dev/null; then
            echo -e "${PASS} File '/tmp/hello.txt' found in 'my-web'."
        else
            echo -e "${FAIL} File '/tmp/hello.txt' NOT found in 'my-web'."
            echo -e "${HINT} Check if you ran 'podman exec my-web sh -c \"echo ... > /tmp/hello.txt\"'."
        fi
    else
        echo -e "${FAIL} Container 'my-web' NOT found."
        echo -e "${HINT} Ensure you started the container with '--name my-web'."
    fi

    # 2. my-env container
    if podman ps -a --format "{{.Names}}" | grep -q "my-env"; then
        echo -e "${PASS} Container 'my-env' found."
        ENV_VAL=$(podman logs my-env 2>/dev/null | grep "exam=ex188")
        if [[ -n "$ENV_VAL" ]]; then
            echo -e "${PASS} Environment variable 'exam=ex188' verified in logs."
        else
            echo -e "${FAIL} Environment variable 'exam=ex188' NOT found in logs."
            echo -e "${HINT} Run the container with '-e exam=ex188' and ensure 'env' command is executed."
        fi
    else
        echo -e "${INFO} Container 'my-env' not found (may have been removed). Skipping log check."
        echo -e "${HINT} Ensure you didn't use '--rm' if you want logs to persist after exit."
    fi
}

grade_ex02() {
    echo -e "\n${INFO} Grading Exercise 02: Image Management..."
    IMG="localhost:5000/my-custom-app:v1"
    if podman inspect "$IMG" &>/dev/null; then
        echo -e "${PASS} Image '$IMG' exists."
        USER_ID=$(podman inspect -f '{{.Config.User}}' "$IMG")
        if [[ "$USER_ID" == "1001" ]]; then
            echo -e "${PASS} Image runs as non-root user (1001)."
        else
            echo -e "${FAIL} Image user is '$USER_ID', expected '1001'."
            echo -e "${HINT} Add 'USER 1001' to your Containerfile."
        fi
    else
        echo -e "${FAIL} Image '$IMG' NOT found."
        echo -e "${HINT} Build the image with 'podman build -t localhost:5000/my-custom-app:v1 .'."
    fi
}

grade_ex03() {
    echo -e "\n${INFO} Grading Exercise 03: Persistent Storage..."
    if podman inspect persistent-web &>/dev/null; then
        echo -e "${PASS} Container 'persistent-web' exists."
        MOUNTS=$(podman inspect persistent-web --format '{{json .Mounts}}')
        # Check for bind mount and SELinux
        if [[ "$MOUNTS" == *"~/ex188-data/html"* || "$MOUNTS" == *"/ex188-data/html"* ]] && [[ "$MOUNTS" == *"/usr/share/nginx/html"* ]]; then
            echo -e "${PASS} Bind mount detected at '/usr/share/nginx/html'."
        else
            echo -e "${FAIL} Correct bind mount NOT detected."
            echo -e "${HINT} Use '-v ~/ex188-data/html:/usr/share/nginx/html:Z'."
        fi
    else
        echo -e "${FAIL} Container 'persistent-web' NOT found."
        echo -e "${HINT} Run container with '--name persistent-web'."
    fi

    if podman volume exists my-db-data; then
        echo -e "${PASS} Volume 'my-db-data' exists."
    else
        echo -e "${FAIL} Volume 'my-db-data' NOT found."
        echo -e "${HINT} Create the volume using 'podman volume create my-db-data'."
    fi
}

grade_ex04() {
    echo -e "\n${INFO} Grading Exercise 04: Networking..."
    if podman network exists ex188-net; then
        echo -e "${PASS} Network 'ex188-net' exists."
    else
        echo -e "${FAIL} Network 'ex188-net' NOT found."
        echo -e "${HINT} Create the network using 'podman network create ex188-net'."
    fi

    if podman inspect web-port &>/dev/null; then
        PORT=$(podman port web-port | grep "80/tcp" | cut -d: -f2)
        if [[ "$PORT" == "8081" ]]; then
            echo -e "${PASS} 'web-port' correctly mapped to host port 8081."
        else
            echo -e "${FAIL} 'web-port' mapped to '$PORT', expected '8081'."
            echo -e "${HINT} Use '-p 8081:80' when running the container."
        fi
    else
        echo -e "${FAIL} Container 'web-port' NOT found."
        echo -e "${HINT} Run the container with '--name web-port'."
    fi
}

grade_ex05() {
    echo -e "\n${INFO} Grading Exercise 05: Pods..."
    if podman pod exists web-pod; then
        echo -e "${PASS} Pod 'web-pod' exists."
        if podman ps --filter pod=web-pod --format "{{.Names}}" | grep -q "pod-web"; then
            echo -e "${PASS} Container 'pod-web' found in 'web-pod'."
        else
            echo -e "${FAIL} Container 'pod-web' NOT found in 'web-pod'."
            echo -e "${HINT} Add container using '--pod web-pod'."
        fi
    else
        echo -e "${FAIL} Pod 'web-pod' NOT found."
        echo -e "${HINT} Create pod using 'podman pod create --name web-pod'."
    fi
}

grade_ex06() {
    echo -e "\n${INFO} Grading Exercise 06: Systemd..."
    if systemctl --user is-active --quiet container-auto-web.service; then
        echo -e "${PASS} Service 'container-auto-web.service' is ACTIVE."
        UNIT_FILE="$HOME/.config/systemd/user/container-auto-web.service"
        if [[ -f "$UNIT_FILE" ]] && grep -q "\-\-new" "$UNIT_FILE"; then
            echo -e "${PASS} Unit file uses '--new' flag."
        else
            echo -e "${FAIL} Unit file missing '--new' flag or not found at $UNIT_FILE."
            echo -e "${HINT} Generate with 'podman generate systemd --new --name auto-web --files'."
        fi
    else
        echo -e "${FAIL} Service 'container-auto-web.service' is NOT active."
        echo -e "${HINT} Ensure you ran 'systemctl --user enable --now container-auto-web.service'."
    fi
}

grade_ex07() {
    echo -e "\n${INFO} Grading Exercise 07: Advanced Topics..."

    # Check for secrets
    if podman secret ls | grep -q "db-password\|api-key"; then
        echo -e "${PASS} Secrets found (db-password or api-key)."
    else
        echo -e "${FAIL} No secrets found."
        echo -e "${HINT} Create secrets using 'podman secret create'."
    fi

    # Check for skopeo usage (just verify skopeo is available)
    if command -v skopeo &>/dev/null; then
        echo -e "${PASS} skopeo is available."
    else
        echo -e "${FAIL} skopeo is NOT installed."
        echo -e "${HINT} Install skopeo using 'dnf install skopeo'."
    fi

    # Check for saved images
    if [[ -f /tmp/my-image.tar ]]; then
        echo -e "${PASS} Saved image found at /tmp/my-image.tar."
    else
        echo -e "${INFO} No saved image at /tmp/my-image.tar (optional check)."
    fi

    echo -e "${INFO} Exercise 07 is mostly self-guided. Ensure you practiced:"
    echo -e "  - ARG vs ENV in Containerfiles"
    echo -e "  - ENTRYPOINT vs CMD"
    echo -e "  - podman events"
    echo -e "  - podman save/load vs export/import"
    echo -e "  - skopeo inspect/copy"
    echo -e "  - podman secret create/use"
}

grade_mock() {
    # Reusing logic from the previously verified grade-exam.sh
    if [[ -f "./grade-exam.sh" ]]; then
        ./grade-exam.sh
    else
        echo -e "${FAIL} grade-exam.sh not found in current directory."
    fi
}

clear
echo "=========================================="
echo "      EX188 Lab Multi-Grader Tool         "
echo "=========================================="
echo "Select an option to grade:"
PS3="Enter choice (1-9): "
options=("Exercise 01 (Containers)" "Exercise 02 (Images)" "Exercise 03 (Storage)" "Exercise 04 (Networking)" "Exercise 05 (Pods)" "Exercise 06 (Systemd)" "Exercise 07 (Advanced)" "Mock Exam" "Exit")

select opt in "${options[@]}"
do
    case $opt in
        "${options[0]}") grade_ex01 ;;
        "${options[1]}") grade_ex02 ;;
        "${options[2]}") grade_ex03 ;;
        "${options[3]}") grade_ex04 ;;
        "${options[4]}") grade_ex05 ;;
        "${options[5]}") grade_ex06 ;;
        "${options[6]}") grade_ex07 ;;
        "${options[7]}") grade_mock ;;
        "Exit") break ;;
        *) echo "Invalid option $REPLY" ;;
    esac
done
