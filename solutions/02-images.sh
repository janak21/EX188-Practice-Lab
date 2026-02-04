# Solutions for Exercise 02

# 1. Create Containerfile
mkdir -p custom-app
cd custom-app
cat <<EOF > Containerfile
FROM registry.access.redhat.com/ubi9/ubi:latest
LABEL maintainer="student@example.com"
RUN dnf install -y python3 && dnf clean all
WORKDIR /app
COPY app.py .
USER 1001
CMD ["python3", "app.py"]
EOF

echo 'print("Hello from Custom Image")' > app.py

# 2. Build
podman build -t localhost:5000/my-custom-app:v1 .

# 3. Test
podman run --rm localhost:5000/my-custom-app:v1

# 4. Push
podman tag localhost:5000/my-custom-app:v1 localhost:5000/my-custom-app:latest
# Assuming local registry is insecure
podman push --tls-verify=false localhost:5000/my-custom-app:v1
podman push --tls-verify=false localhost:5000/my-custom-app:latest
