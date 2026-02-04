# Solutions for Exercise 04

# 1. Port Mapping Specific IP
podman run -d --name web-port -p 127.0.0.1:8081:80 docker.io/library/httpd:2.4
# Test
curl 127.0.0.1:8081
# Should fail or not resolve if tried on external IP (though hard to test on localhost single interface, verify with `podman port web-port`)

# 2. Custom Network
podman network create ex188-net
podman run -d --name container-a --net ex188-net registry.access.redhat.com/ubi9/ubi sleep infinity
podman run -d --name container-b --net ex188-net registry.access.redhat.com/ubi9/ubi sleep infinity
podman exec container-a ping -c 2 container-b

# 3. Host Network
podman run -d --name net-host --net host docker.io/library/nginx
# Use sudo if permission denied then delete the container once exercise is completed
# Verify
# ss -tulpn | grep 80
# or podman inspect net-host --format '{{.NetworkSettings.Networks}}' (should be empty or host)
