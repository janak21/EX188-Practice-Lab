# Solutions for Exercise 05

# 1. Simple Pod
# Note: Publish port on the POD, not the containers inside usually
podman pod create --name web-pod -p 8080:80

# 2. Add containers
podman run -d --pod web-pod --name pod-web docker.io/library/nginx
podman run -d --pod web-pod --name pod-utils registry.access.redhat.com/ubi9/ubi sleep infinity

# Verify
podman exec -it pod-utils curl localhost:80

# 3. Shared Volume
podman pod rm -f web-pod
podman volume create pod-data
podman pod create --name web-pod -p 8080:80
podman run -d --pod web-pod --name writer -v pod-data:/shared registry.access.redhat.com/ubi9/ubi sh -c "while true; do date >> /shared/time.txt; sleep 5; done"
podman run -d --pod web-pod --name reader -v pod-data:/data registry.access.redhat.com/ubi9/ubi sleep infinity
# Verify
podman exec reader tail -f /data/time.txt

# 4. Kube Play
podman generate kube web-pod > web-pod.yaml
podman pod rm -f web-pod
podman play kube web-pod.yaml
