#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

mkdir -p logs

docker logs minecraft > logs/minecraft.log 2>&1
docker logs mysql > logs/mysql.log 2>&1

echo "Updated:"
echo "  logs/minecraft.log"
echo "  logs/mysql.log"
