#!/usr/bin/env bash
set -euo pipefail

# start.sh - Tự động chuẩn bị config và khởi chạy RADAR compose stack
# Chạy từ: dcompose-stack/radar-cp-hadoop-stack

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "Running start from $SCRIPT_DIR"

# 1) Copy templates if they don't exist (non-destructive)
echo "Copying template config files if missing..."
cp -n "$SCRIPT_DIR/etc/env.template" "$SCRIPT_DIR/.env" || true
cp -n "$SCRIPT_DIR/etc/smtp.env.template" "$SCRIPT_DIR/etc/smtp.env" || true
cp -n "$SCRIPT_DIR/etc/radar-backend/radar.yml.template" "$SCRIPT_DIR/etc/radar-backend/radar.yml" || true
mkdir -p "$SCRIPT_DIR/etc/managementportal/config"
cp -n "$SCRIPT_DIR/etc/managementportal/config/oauth_client_details.csv.template" "$SCRIPT_DIR/etc/managementportal/config/oauth_client_details.csv" || true

# 2) Create expected host directories for volumes (requires sudo)
echo "Ensuring host volume directories exist (sudo may be required)..."
sudo mkdir -p /usr/local/var/lib/docker
sudo chown "$USER":"$(id -g -n)" /usr/local/var/lib/docker || true

# Common data dirs referenced in .env
sudo mkdir -p /usr/local/var/lib/docker/mongodb
sudo mkdir -p /usr/local/var/lib/docker/postgres
sudo mkdir -p /usr/local/var/lib/docker/hdfs-data-1
sudo mkdir -p /usr/local/var/lib/docker/hdfs-data-2
sudo mkdir -p /usr/local/var/lib/docker/hdfs-data-3
sudo mkdir -p /usr/local/var/lib/docker/hdfs-name-1
sudo mkdir -p /usr/local/var/lib/docker/hdfs-name-2
sudo chown -R "$USER":"$(id -g -n)" /usr/local/var/lib/docker || true

echo "Prepared config and directories. Now running installer (this will build images and start compose)."

# 3) Run the provided installer if present; it wraps docker compose and does extra setup
if [ -x "$SCRIPT_DIR/bin/radar-docker" ]; then
  echo "Running installer ./bin/radar-docker install (uses sudo internally)..."
  # Use bash -c so installer can cd and run properly under sudo
  sudo bash -c "cd '$SCRIPT_DIR' && ./bin/radar-docker install"
else
  echo "Installer not found or not executable; falling back to docker compose up -d --build"
  sudo bash -c "cd '$SCRIPT_DIR' && docker compose up -d --build"
fi

echo "Deployment command finished. Check services with: docker compose ps"

exit 0
