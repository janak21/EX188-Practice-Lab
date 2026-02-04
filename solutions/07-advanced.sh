#!/bin/bash
# Solution for Exercise 07: Advanced Topics

# Part 1: ARG vs ENV
mkdir -p ~/arg-demo && cd ~/arg-demo
cat > Containerfile << 'EOF'
FROM registry.access.redhat.com/ubi9/ubi
ARG APP_VERSION=1.0
ENV APP_VERSION=${APP_VERSION}
RUN echo "Building version: $APP_VERSION" > /version.txt
CMD ["cat", "/version.txt"]
EOF
podman build -t arg-test:default .
podman build --build-arg APP_VERSION=2.5 -t arg-test:custom .
podman run --rm arg-test:default
podman run --rm arg-test:custom

# Part 2: ENTRYPOINT vs CMD
mkdir -p ~/entrypoint-demo && cd ~/entrypoint-demo
cat > Containerfile << 'EOF'
FROM registry.access.redhat.com/ubi9/ubi
ENTRYPOINT ["echo", "Hello"]
CMD ["World"]
EOF
podman build -t ep-test .
podman run --rm ep-test
podman run --rm ep-test Galaxy
podman run --rm --entrypoint /bin/bash ep-test -c "echo Override"

# Part 3: Container events (run this in separate terminal)
# podman events --filter event=start --filter event=stop
# podman events --since 5m

# Part 4: Image save/load
podman save -o /tmp/my-image.tar arg-test:default
podman rmi arg-test:default
podman load -i /tmp/my-image.tar
podman images | grep arg-test

# Part 5: Container export/import
podman run -d --name export-test registry.access.redhat.com/ubi9/ubi sleep infinity
podman exec export-test touch /testfile.txt
podman export export-test -o /tmp/container-fs.tar
podman rm -f export-test
podman import /tmp/container-fs.tar imported-image:v1
podman run --rm imported-image:v1 ls /testfile.txt

# Part 6: Skopeo
skopeo inspect docker://registry.access.redhat.com/ubi9/ubi | head -20
skopeo copy docker://docker.io/library/alpine:latest docker://localhost:5000/alpine:latest --dest-tls-verify=false
skopeo list-tags docker://localhost:5000/alpine --tls-verify=false

# Part 7: Secrets
echo "supersecret123" | podman secret create db-password -
podman secret ls
podman run --rm --secret db-password registry.access.redhat.com/ubi9/ubi cat /run/secrets/db-password

echo "file-based-secret" > /tmp/api-key.txt
podman secret create api-key /tmp/api-key.txt
podman run --rm --secret api-key registry.access.redhat.com/ubi9/ubi cat /run/secrets/api-key
podman run --rm --secret api-key,target=/app/config/key.txt registry.access.redhat.com/ubi9/ubi cat /app/config/key.txt

# Cleanup
podman secret rm db-password api-key 2>/dev/null || true
podman rmi arg-test:default arg-test:custom ep-test imported-image:v1 2>/dev/null || true
rm -rf ~/arg-demo ~/entrypoint-demo /tmp/my-image.tar /tmp/container-fs.tar /tmp/api-key.txt
