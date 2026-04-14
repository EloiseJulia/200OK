#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

docker compose up -d
docker compose ps

echo
echo "Waiting for minecraft to become healthy..."

i=0
while [ "$i" -lt 30 ]; do
  status="$(docker inspect minecraft --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}')"
  echo "minecraft status: $status"
  if [ "$status" = "healthy" ]; then
    break
  fi
  i=$((i + 1))
  sleep 2
done

echo
docker compose ps
