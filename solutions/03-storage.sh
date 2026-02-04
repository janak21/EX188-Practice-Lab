# Solutions for Exercise 03

# 1. Bind Mount (SELinux :Z is critical if enforcing)
podman run -d --name persistent-web -p 8080:80 -v ~/ex188-data/html:/usr/share/nginx/html:Z docker.io/library/nginx
curl localhost:8080

# 2. Modify
echo "Updated Content" > ~/ex188-data/html/index.html
curl localhost:8080

# 3. Read-Only
podman stop persistent-web
podman rm persistent-web
podman run -d --name persistent-web -p 8080:80 -v ~/ex188-data/html:/usr/share/nginx/html:ro docker.io/library/nginx
# Verification (should fail)
podman exec persistent-web touch /usr/share/nginx/html/test.txt

# 4. Named Volume
podman volume create my-db-data
podman run --name db-test -v my-db-data:/data registry.access.redhat.com/ubi9/ubi touch /data/verification_file
podman rm db-test
podman run --rm --name db-verify -v my-db-data:/data registry.access.redhat.com/ubi9/ubi ls /data/verification_file
