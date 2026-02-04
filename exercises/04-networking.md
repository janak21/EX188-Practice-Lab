# Exercise 04: Networking

**Goal:** Manage container networking and communication.

## Tasks

1.  **Port Mapping**:
    - Run an httpd container `web-port` mapping specific IP: 127.0.0.1, host port 8081, container port 80.
    - Verify it is strictly accessible from 127.0.0.1:8081.

2.  **Custom Network**:
    - Create a custom podman network named `ex188-net`.
    - Run `container-a` (ubi9) on this network.
    - Run `container-b` (ubi9) on this network.
    - Verify `container-a` can ping `container-b` by name.

3.  **Host Network**:
    - Run a container `net-host` using `docker.io/library/nginx` with `--net=host`.
    - NOTE: This might conflict if you have local services on port 80. If so, just observe the command structure.
    - Verify `netstat -tulpn` (on host) shows nginx listening directly on host interface (standard non-root podman might behave differently regarding privileged ports, try using a high port image or standard user if issues arise). *For the exam, knowing `--net=host` is sufficient.*

## Verification
- `podman network ls`
- `podman network inspect ex188-net`
