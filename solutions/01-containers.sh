# Solutions for Exercise 01

# 1. Run container
podman run -d --name my-web docker.io/library/httpd:2.4
podman ps

# 2. Inspect
podman inspect -f '{{.NetworkSettings.IPAddress}}' my-web
podman inspect -f '{{.Config.Cmd}}' my-web
# OR
podman inspect my-web | grep Cmd

# 3. Exec
podman exec my-web sh -c 'echo "Hello EX188" > /tmp/hello.txt'
podman exec my-web ls /tmp/

# 4. Copy
echo "Host file" > local.txt
podman cp local.txt my-web:/tmp/local_copy.txt
podman cp my-web:/usr/local/apache2/conf/httpd.conf ./httpd.conf

# 5. Env
podman run --rm --name my-env -e exam=ex188 registry.access.redhat.com/ubi9/ubi env

# 6. Cleanup
podman stop my-web my-env 2>/dev/null
podman rm my-web my-env 2>/dev/null
