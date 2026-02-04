# EX188 Mock Exam (Interconnected Scenario)

**Time Limit**: 2.5 Hours
**Format**: Interconnected "Snowball" Scenario
**Constraint**: Tasks must be completed in order. Failure in early tasks will block later tasks.

## Scenario: The "Alpha-Corp" Logistics Application

You are the container administrator for Alpha-Corp. You have been tasked with deploying a new internal logistics application. The application has strict security and storage requirements. You must build the base infrastructure, package the application, and deploy it as a highly available service.

---

### Task 1: Secure Base Image
Create a Containerfile in `~/exam-work/base` (create directory) to build a base image.
- **Image Tag**: `localhost:5000/alpha-base:v1`
- **Base**: `registry.access.redhat.com/ubi9/ubi`
- **User**: Create a user named `svc-user` with UID `3000`.
- **Packages**: Install `python3`.
- **Constraint**: The image MUST NOT run as root by default. user `svc-user` must be the default user.

### Task 2: Application Image (Inheritance)
Create a Containerfile in `~/exam-work/app` to build the application image.
- **Image Tag**: `localhost:5000/logistics-app:v1`
- **Base**: FROM `localhost:5000/alpha-base:v1` (The image you built in Task 1).
- **Application Code**:
    - Create a file `app.py` in the build directory. Content: `import time; print("Alpha Logistics Running"); time.sleep(3600)`
    - Copy `app.py` to `/opt/app/`.
- **Environment**: Set `APP_MODE=production`.
- **Command**: Run the python script.

### Task 3: Distribution
- Push both `alpha-base:v1` and `logistics-app:v1` to your local registry (`localhost:5000`).
- **Verify**: Remove the local copies of the images (`podman rmi ...`) and verify you can pull `logistics-app:v1` back from the registry.

### Task 4: Deployment (The Pod)
Create a pod named `logistics-pod`.
- **Ports**: Map host port `8888` to container port `8080`.
- **Container 1**: Name it `app-svc`. Use the `logistics-app:v1` image **pulled from the registry**.
- **Container 2**: Name it `sidecar-logger`. Use `registry.access.redhat.com/ubi9/ubi`.
- **Shared Storage**:
    - Create a volume named `log-vol`.
    - Both containers must mount this volume at `/var/log/app`.
    - `app-svc` must have read-write access.
    - `sidecar-logger` must have **read-only** access.

### Task 5: Automation (Systemd)
Configure `logistics-pod` to start automatically on system boot.
- Generate a systemd user service named `container-logistics-pod.service`.
- **Critical**: Ensure the service uses the `--new` configuration to always create fresh containers on start.
- Enable and start the service.
- **Verification**: Reboot your machine (or simulate by stopping the pod and restarting the service). The pod must come up automatically.

### Task 6: Restricted Network (Troubleshooting)
Create a new container `internal-tool` using `ubi9/ubi` attached to a network named `secure-net`.
- **Constraint**: This container should **NOT** be able to communicate with `logistics-pod` on the default bridge network.
- Verify isolation (ping should fail).

---
**End of Exam**
