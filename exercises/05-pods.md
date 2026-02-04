# Exercise 05: Podman Pods

**Goal:** Create and manage pods, multi-container applications sharing resources.

## Tasks

1.  **Create a Simple Pod**:
    - Create a pod named `web-pod` that exposes port 8080 on the host to port 80 in the pod.

2.  **Add Containers to Pod**:
    - Run a container `pod-web` (nginx) inside `web-pod`.
    - Run a container `pod-utils` (ubi9) inside `web-pod`.
    - **Verify Internal Communication**:
        - Exec into `pod-utils`: `podman exec -it pod-utils /bin/bash`
        - Run `curl localhost:80`. You should see the Nginx welcome page from `pod-web`.
        - *Explanation*: Containers in the same pod share the localhost network namespace.

3.  **Shared Volume in Pod**:
    - Create a volume `pod-data`.
    - Stop and remove the previous pod and its containers (`podman pod rm -f web-pod`).
    - Re-create `web-pod` (port 8080:80).
    - Run `writer` container (ubi9) in `web-pod` mounting `pod-data` at `/shared`. Command: `sh -c "while true; do date >> /shared/time.txt; sleep 5; done"`
    - Run `reader` container (ubi9) in `web-pod` mounting `pod-data` at `/data`.
    - Exec into `reader` and `tail -f /data/time.txt` to see updates from `writer`.

4.  **Generate YAML from Pod** (Kube Play):
    - Generate a Kubernetes YAML file from your running `web-pod`.
    - Save it to `web-pod.yaml`.
    - Stop/remove the pod.
    - Re-create the pod using `podman play kube web-pod.yaml`.

## Verification
- `podman pod ps`
- `podman ps -p` (to see which pod a container belongs to)
