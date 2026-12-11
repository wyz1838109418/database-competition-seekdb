#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
docker exec "$CONTAINER" cat /var/lib/seekdb/run/telemetry.json | \
  python3 -c 'import json,sys,uuid; value=json.load(sys.stdin)["content"]["id"]; uuid.UUID(value); print(value)'
