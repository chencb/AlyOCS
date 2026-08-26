#!/usr/bin/env bash
#
# Per-boot startup for the local SASL memcached test server.
# Idempotent: exits cleanly if the server is already listening on the port.
set -euo pipefail

MEMCACHED_HOST="${MEMCACHED_HOST:-127.0.0.1}"
MEMCACHED_PORT="${MEMCACHED_PORT:-11211}"

if (exec 3<>"/dev/tcp/${MEMCACHED_HOST}/${MEMCACHED_PORT}") 2>/dev/null; then
  echo "[start-memcached] already listening on ${MEMCACHED_HOST}:${MEMCACHED_PORT}, nothing to do."
  exit 0
fi

echo "[start-memcached] starting memcached with SASL on ${MEMCACHED_HOST}:${MEMCACHED_PORT} ..."
# -S enables SASL auth (forces binary protocol, matching Aliyun OCS clients).
exec memcached -S -p "${MEMCACHED_PORT}" -l "${MEMCACHED_HOST}"
