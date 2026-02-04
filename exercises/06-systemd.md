# Exercise 06: Systemd Integration

**Goal:** Configure containers to start automatically using systemd.

## Prerequisites
- You must create the container first before generating the systemd unit.

## Tasks

1.  **Prepare Container**:
    - Run a container named `auto-web` (httpd) on port 8082.
    - Ensure it has a name (essential for systemd generation).

2.  **Generate Systemd Unit**:
    - Generate a systemd unit file for this container.
    - **Rootless mode details**:
        - Store the file in `~/.config/systemd/user/`. (Create directory if missing).
        - Filename should be `container-auto-web.service`.
        - Command: `podman generate systemd --new --name auto-web --files ...` (check exact flags).

3.  **Enable and Start Service**:
    - Stop the manually running container `podman stop auto-web` and remove it `podman rm auto-web` (The `--new` flag in systemd file takes care of creation, but clearing manual state is good practice to test).
    - Reload systemd daemon: `systemctl --user daemon-reload`.
    - Enable and start the service: `systemctl --user enable --now container-auto-web`.

4.  **Verification**:
    - `podman ps` should show the container running.
    - Reboot simulation: `systemctl --user restart container-auto-web`.
    - `systemctl --user status container-auto-web`.

## Note
- In the exam, stick to `container-` prefix if generated automatically.
- Ensure user lingering is enabled (usually default in exam environment, but good to know `loginctl enable-linger`).

## specific tips
- Use `--new` flag with `podman generate systemd`. It ensures the container is created fresh on service start, handling ephemeral container lifecycles better.
