#!/usr/bin/env bash
set -euo pipefail

# stop.sh - Dừng và xoá toàn bộ stack RADAR (bao gồm volumes nếu chỉ định)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "Stopping RADAR stack in $SCRIPT_DIR"

cd "$SCRIPT_DIR"
echo "Running: docker compose down"
sudo docker compose down

echo "Done. To remove volumes as well, run: sudo docker compose down -v"

exit 0
