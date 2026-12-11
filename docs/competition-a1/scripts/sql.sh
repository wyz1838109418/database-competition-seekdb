#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
docker_io=(-i)
if [[ -t 0 && -t 1 ]]; then docker_io=(-it); fi
exec docker exec "${docker_io[@]}" "$CONTAINER" bash -c \
  'MYSQL_PWD="$ROOT_PASSWORD" exec mysql --connect-timeout=5 -h127.0.0.1 -P2881 -uroot "$@"' -- "$@"
