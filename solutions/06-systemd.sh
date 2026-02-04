# Solutions for Exercise 06

# 1. Prepare
podman run -d --name auto-web -p 8082:80 docker.io/library/httpd:2.4

# 2. Generate Systemd
mkdir -p ~/.config/systemd/user/
cd ~/.config/systemd/user/
podman generate systemd --new --name auto-web --files
# This creates container-auto-web.service

# 3. Enable
podman stop auto-web
podman rm auto-web
systemctl --user daemon-reload
systemctl --user enable --now container-auto-web

# 4. Verify
podman ps | grep auto-web
systemctl --user status container-auto-web
