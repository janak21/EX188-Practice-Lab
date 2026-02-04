# Exercise 03: Persistent Storage

**Goal:** Manage data persistence using bind mounts.

## Prerequisites
- Ensure `~/ex188-data/html/index.html` exists (created by setup script).

## Tasks

1.  **Bind Mount (Web Server)**:
    - Run a container named `persistent-web` using `docker.io/library/nginx`.
    - Bind mount the host directory `~/ex188-data/html` to `/usr/share/nginx/html` inside the container.
    - Map host port 8080 to container port 80.
    - **SELinux**: Ensure you handle SELinux labeling correctly (using `:Z` or `:z` option).
    - Verify by `curl localhost:8080`. You should see "Welcome to EX188 Practice".

2.  **Modify Data**:
    - Edit `~/ex188-data/html/index.html` on the host. Change content to "Updated Content".
    - `curl localhost:8080` again. The content should change immediately.

3.  **Read-Only Mount**:
    - Stop and remove `persistent-web`.
    - Re-run it, but mount the directory as **read-only** (`:ro`).
    - Try to `podman exec` into the container and modify `/usr/share/nginx/html/index.html`. It should fail.

4.  **Volume Management** (Named Volumes):
    - Create a named volume `my-db-data`.
    - Run a container `db-test` (image `ubi9/ubi`) that mounts this volume to `/data`.
    - Create a file in `/data` inside the container.
    - Remove the container (not the volume).
    - Run a new container `db-verify` mounting the same volume. Verify the file still exists.

## Verification
- If you get "Permission Denied" errors, you likely forgot the `:Z` flag for SELinux (if SELinux is enforcing).
