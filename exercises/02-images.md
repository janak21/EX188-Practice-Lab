# Exercise 02: Image Management

**Goal:** Understand how to build, tag, and push images using Containerfiles.

## Tasks

1.  **Create a Containerfile**:
    - Create a directory named `custom-app` and cd into it.
    - Create a file named `Containerfile` (or `Dockerfile`).
    - **Base Image**: Use `registry.access.redhat.com/ubi9/ubi:latest`.
    - **Author**: Add a label `maintainer="student@example.com"`.
    - **Install**: Install `python3` (hint: use `dnf install -y python3` and clean metadata if possible).
    - **Workdir**: Set working directory to `/app`.
    - **Content**: Copy a script `app.py` (you need to create this) into `/app`.
        - `app.py` content: `print("Hello from Custom Image")`
    - **User**: Ensure the container runs as a non-root user (e.g., create a user or use ID 1001).
    - **Command**: Set the default command to run `python3 app.py`.

2.  **Build the Image**:
    - Build the image with the tag `localhost:5000/my-custom-app:v1`.

3.  **Test the Image**:
    - Run a container from this new image.
    - Verify it prints "Hello from Custom Image" and exits.

4.  **Tagging and Pushing**:
    - Tag the image as `localhost:5000/my-custom-app:latest`.
    - Push both `v1` and `latest` tags to the local registry (localhost:5000).
    - *Note: Since the registry is insecure, you might need --tls-verify=false*.

5.  **Inspect Remote Registry** (Optional/Advanced):
    - Try to list the images in your local registry using `curl` or `skopeo` (e.g., `skopeo list-tags docker://localhost:5000/my-custom-app --tls-verify=false`).

## Verification
- `podman images` should show your new images.
- `podman run --rm localhost:5000/my-custom-app:v1` should work.
