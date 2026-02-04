# Exercise 01: Container Basics

**Goal:** Master the fundamental commands for managing container lifecycles.

## Prerequisites
- Completed `lab-setup.sh`

## Tasks

1.  **Run a simple container**:
    - Run a container named `my-web` using the `docker.io/library/httpd:2.4` image.
    - Run it in detached mode.
    - Verify it is running.

2.  **Inspect container details**:
    - Find the IP address of the `my-web` container.
    - Find the exact command that is running inside the container (hint: `Cmd` or `Entrypoint`).

3.  **Execute commands inside a container**:
    - creating a file named `/tmp/hello.txt` inside the `my-web` container with the content "Hello EX188".
    - Verify the file exists by listing the `/tmp` directory inside the container.

4.  **Copy files to/from container**:
    - Create a file `local.txt` on your host with content "Host file".
    - Copy `local.txt` to `/tmp/local_copy.txt` inside `my-web`.
    - Copy the `/usr/local/apache2/conf/httpd.conf` file from the container to your current directory on the host.

5.  **Environment Variables**:
    - Run a new container named `my-env` using `registry.access.redhat.com/ubi9/ubi` image.
    - Pass an environment variable `exam=ex188`.
    - Make the container runs the `env` command and then exits (hint: just pass the command at the end).
    - Check the logs to verify the variable is set.

6.  **Cleanup**:
    - Stop and remove both `my-web` and `my-env` containers.

## Verification
- Use `podman ps` and `podman ps -a` to track your containers.
- Use `podman logs <container>` to see output.
