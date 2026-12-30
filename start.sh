#!/bin/sh
set -eu

# Railway assigns the listening port at runtime. Jellyswarrm reads its
# own JELLYSWARRM_PORT setting, so bridge Railway's PORT into it.
export JELLYSWARRM_HOST="${JELLYSWARRM_HOST:-0.0.0.0}"
export JELLYSWARRM_PORT="${PORT:-${JELLYSWARRM_PORT:-3000}}"
export JELLYSWARRM_PUBLIC_ADDRESS="${JELLYSWARRM_PUBLIC_ADDRESS:-${RAILWAY_PUBLIC_DOMAIN:-localhost}}"

exec /app/jellyswarrm-proxy
