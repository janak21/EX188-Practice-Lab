# Exercise 07: Advanced Topics

**Goal:** Master the remaining EX188 exam objectives not covered in previous exercises.

## Tasks

### Part 1: ARG vs ENV in Containerfiles

1.  **Create a Containerfile with ARG**:
    - Create a directory `~/arg-demo` and cd into it.
    - Create a Containerfile:
      ```dockerfile
      FROM registry.access.redhat.com/ubi9/ubi
      ARG APP_VERSION=1.0
      ENV APP_VERSION=${APP_VERSION}
      RUN echo "Building version: $APP_VERSION" > /version.txt
      CMD ["cat", "/version.txt"]
      ```
    - Build with default ARG: `podman build -t arg-test:default .`
    - Build with custom ARG: `podman build --build-arg APP_VERSION=2.5 -t arg-test:custom .`
    - Run both and compare output.

### Part 2: ENTRYPOINT vs CMD

2.  **Understand the difference**:
    - Create a directory `~/entrypoint-demo` with this Containerfile:
      ```dockerfile
      FROM registry.access.redhat.com/ubi9/ubi
      ENTRYPOINT ["echo", "Hello"]
      CMD ["World"]
      ```
    - Build: `podman build -t ep-test .`
    - Run: `podman run --rm ep-test` → Output: "Hello World"
    - Run: `podman run --rm ep-test Galaxy` → Output: "Hello Galaxy"
    - **Key point**: ENTRYPOINT is fixed; CMD provides default arguments.

3.  **Override ENTRYPOINT**:
    - Run: `podman run --rm --entrypoint /bin/bash ep-test -c "echo Override"`
    - Notice ENTRYPOINT can be overridden with `--entrypoint`.

### Part 3: Container Events

4.  **Monitor container events**:
    - In terminal 1: `podman events --filter event=start --filter event=stop`
    - In terminal 2: Start and stop a container.
    - Observe events appear in terminal 1.
    - Try: `podman events --since 5m` to see recent events.

### Part 4: Image Backup vs Container Export

5.  **Save an image (preserves layers)**:
    - `podman save -o /tmp/my-image.tar localhost:5000/my-custom-app:v1`
    - `podman rmi localhost:5000/my-custom-app:v1`
    - `podman load -i /tmp/my-image.tar`
    - Verify: `podman images | grep my-custom-app`

6.  **Export a container (filesystem only, single layer)**:
    - `podman run -d --name export-test registry.access.redhat.com/ubi9/ubi sleep infinity`
    - `podman exec export-test touch /testfile.txt`
    - `podman export export-test -o /tmp/container-fs.tar`
    - `podman import /tmp/container-fs.tar imported-image:v1`
    - Run: `podman run --rm imported-image:v1 ls /testfile.txt`

    > **Exam tip**: Use `save/load` for images, `export/import` for containers.

### Part 5: Skopeo

7.  **Inspect remote images**:
    - `skopeo inspect docker://registry.access.redhat.com/ubi9/ubi`
    - `skopeo inspect --config docker://registry.access.redhat.com/ubi9/ubi | jq .`

8.  **Copy images between registries**:
    - `skopeo copy docker://docker.io/library/nginx:alpine docker://localhost:5000/nginx:alpine --dest-tls-verify=false`
    - Verify: `skopeo list-tags docker://localhost:5000/nginx --tls-verify=false`

9.  **Delete image from registry** (if supported):
    - `skopeo delete docker://localhost:5000/nginx:alpine --tls-verify=false`

### Part 6: Podman Secrets

10. **Create and use a secret**:
    - Create a secret: `echo "supersecret123" | podman secret create db-password -`
    - List secrets: `podman secret ls`
    - Run container with secret:
      ```bash
      podman run --rm --secret db-password \
        registry.access.redhat.com/ubi9/ubi \
        cat /run/secrets/db-password
      ```
    - Output should be: `supersecret123`

11. **Use secret from file**:
    - `echo "file-based-secret" > /tmp/api-key.txt`
    - `podman secret create api-key /tmp/api-key.txt`
    - Test it: `podman run --rm --secret api-key ubi9/ubi cat /run/secrets/api-key`

12. **Mount secret to custom path**:
    - `podman run --rm --secret api-key,target=/app/config/key.txt ubi9/ubi cat /app/config/key.txt`

## Cleanup

```bash
podman rm -f export-test 2>/dev/null || true
podman secret rm db-password api-key 2>/dev/null || true
podman rmi arg-test:default arg-test:custom ep-test imported-image:v1 2>/dev/null || true
rm -rf ~/arg-demo ~/entrypoint-demo /tmp/my-image.tar /tmp/container-fs.tar /tmp/api-key.txt
```

## Verification
- Understand when to use ARG (build-time) vs ENV (runtime).
- Know ENTRYPOINT fixes the command; CMD provides defaults.
- Practice `podman events`, `podman save/load`, `podman export/import`.
- Be comfortable with `skopeo inspect` and `skopeo copy`.
- Know how to create and mount secrets with `podman secret`.
