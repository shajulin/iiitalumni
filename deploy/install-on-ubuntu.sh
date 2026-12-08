#!/usr/bin/env bash
# Install the alumni site on an existing Ubuntu server/container (no Docker).
# Run from the unzipped folder:  sudo bash deploy/install-on-ubuntu.sh
set -euo pipefail
cd "$(dirname "$0")/.."
apt-get update
apt-get install -y nginx
install -d -m 755 /var/www/alumni
install -m 644 index.html /var/www/alumni/index.html
install -m 644 deploy/nginx-alumni.conf /etc/nginx/sites-available/alumni.conf
ln -sf /etc/nginx/sites-available/alumni.conf /etc/nginx/sites-enabled/alumni.conf
rm -f /etc/nginx/sites-enabled/default
nginx -t
if command -v systemctl >/dev/null && systemctl is-system-running >/dev/null 2>&1; then
  systemctl enable --now nginx && systemctl reload nginx
else
  (pgrep -x nginx >/dev/null && nginx -s reload) || nginx
fi
echo "Done. Test with: curl -I http://localhost/"
