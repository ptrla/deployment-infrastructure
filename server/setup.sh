#!/bin/bash
# Prepares a fresh server for the sites. Safe to run again. Run as root on the server, with Docker installed:
#   setup.sh <site> "<public SSH key of that site's GitHub Actions>"
set -euo pipefail

site="$1"
public_key="$2"

# GitHub Actions log in as `deploy`. The group `docker` is as powerful as root, so keep its keys as safe as a root password.
id deploy > /dev/null 2>&1 || useradd -m -s /bin/bash -G docker deploy
install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
touch /home/deploy/.ssh/authorized_keys
grep -qxF "$public_key" /home/deploy/.ssh/authorized_keys || echo "$public_key" >> /home/deploy/.ssh/authorized_keys
chown deploy:deploy /home/deploy/.ssh/authorized_keys
chmod 600 /home/deploy/.ssh/authorized_keys

install -d -m 755 /opt/traefik
install -d -m 750 -o deploy -g deploy "/opt/${site}"

echo "Ready: /opt/${site}. Next: make deploy in this repository, then the site's own first deployment."
