# Solutions for Interconnected Mock Exam (Updated with Secrets, ARG, ENTRYPOINT)
set -e

# Cleanup previous attempts
systemctl --user disable --now pod-logistics-pod.service 2>/dev/null || true
podman pod rm -f logistics-pod 2>/dev/null || true
podman volume rm -f log-vol 2>/dev/null || true
podman rm -f internal-tool 2>/dev/null || true
podman network rm secure-net 2>/dev/null || true
podman rmi localhost:5000/logistics-app:v1 localhost:5000/alpha-base:v1 2>/dev/null || true
podman secret rm db-user db-pass 2>/dev/null || true
rm -rf ~/exam-work 2>/dev/null || true

# Task 1: Secure Base Image
mkdir -p ~/exam-work/base
cd ~/exam-work/base
cat <<EOF > Containerfile
FROM registry.access.redhat.com/ubi9/ubi
RUN useradd -u 3000 svc-user
RUN dnf install -y python3 && dnf clean all
USER svc-user
EOF
podman build -t localhost:5000/alpha-base:v1 .

# Task 2: Application Image (with ARG, ENTRYPOINT, CMD)
mkdir -p ~/exam-work/app
cd ~/exam-work/app
cat <<EOF > Containerfile
FROM localhost:5000/alpha-base:v1
ARG BUILD_DATE
LABEL org.opencontainers.image.created="\${BUILD_DATE}"
ENV APP_MODE=production
COPY app.py /opt/app/
ENTRYPOINT ["python3"]
CMD ["/opt/app/app.py"]
EOF
# Create the app.py file
echo 'import time; print("Alpha Logistics Running"); time.sleep(3600)' > app.py
# Build with ARG
podman build --build-arg BUILD_DATE="$(date -Iseconds)" -t localhost:5000/logistics-app:v1 .

# Task 3: Distribution (with backup)
podman push --tls-verify=false localhost:5000/alpha-base:v1
podman push --tls-verify=false localhost:5000/logistics-app:v1
# Backup image
podman save -o ~/exam-work/logistics-app-backup.tar localhost:5000/logistics-app:v1
# Verify
podman rmi -f localhost:5000/logistics-app:v1
podman pull --tls-verify=false localhost:5000/logistics-app:v1

# Task 4: Secrets Configuration
echo "logistics_admin" | podman secret create db-user -
echo "SecureP@ss2024" | podman secret create db-pass -
podman secret ls

# Task 5: Deployment (Pod with secrets)
podman volume exists log-vol || podman volume create log-vol
podman pod create --name logistics-pod -p 8888:8080
podman run -d --pod logistics-pod --name app-svc \
    --secret db-user --secret db-pass \
    -v log-vol:/var/log/app:Z \
    localhost:5000/logistics-app:v1
podman run -d --pod logistics-pod --name sidecar-logger \
    -v log-vol:/var/log/app:ro \
    registry.access.redhat.com/ubi9/ubi sleep infinity

# Task 6: Automation (Systemd)
mkdir -p ~/.config/systemd/user
cd ~/.config/systemd/user
podman generate systemd --new --name logistics-pod --files
podman pod rm -f logistics-pod
systemctl --user daemon-reload
systemctl --user enable --now pod-logistics-pod.service

# Task 7: Restricted Network
podman network create secure-net
podman run -d --name internal-tool --net secure-net registry.access.redhat.com/ubi9/ubi sleep infinity
# Verification:
# podman exec internal-tool ping app-svc (should fail - different networks)

echo "Mock exam setup complete!"
