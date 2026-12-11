#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
docker compose -f compose.yaml up -d
