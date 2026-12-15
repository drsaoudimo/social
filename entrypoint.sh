#!/bin/bash
set -eu

: "${PORT:=8080}"
: "${WS_PATH:=/@pycorav1}"

if [ -z "${UUID:-}" ]; then
  echo "ERROR: set UUID to a valid UUID in the Render environment variables." >&2
  exit 1
fi
if ! printf '%s' "$UUID" | grep -Eq '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'; then
  echo "ERROR: UUID is not in the standard UUID format." >&2
  exit 1
fi
if ! printf '%s' "$WS_PATH" | grep -Eq '^/[A-Za-z0-9_@/-]+$'; then
  echo "ERROR: WS_PATH must start with / and contain only letters, numbers, /, _ or @, -." >&2
  exit 1
fi
if ! printf '%s' "$PORT" | grep -Eq '^[0-9]{1,5}$' || [ "$PORT" -lt 1 ] || [ "$PORT" -gt 65535 ]; then
  echo "ERROR: PORT must be a valid TCP port number." >&2
  exit 1
fi

mkdir -p /etc/xray
export UUID WS_PATH PORT
envsubst '${UUID} ${WS_PATH}' < /etc/xray/config.json.template > /etc/xray/config.json
envsubst '${PORT} ${WS_PATH}' < /etc/nginx/nginx.conf.template > /etc/nginx/conf.d/default.conf

# Check Nginx configuration before starting the services. Avoid running Xray's
# test mode here: it can open the configured inbound socket in the container,
# colliding with the real Xray process on some builds.
nginx -t

xray run -config /etc/xray/config.json &
XRAY_PID=$!
nginx -g 'daemon off;' &
NGINX_PID=$!

cleanup() {
  kill "$XRAY_PID" "$NGINX_PID" 2>/dev/null || true
  wait "$XRAY_PID" "$NGINX_PID" 2>/dev/null || true
}
trap cleanup INT TERM

# Exit the container if either component stops unexpectedly.
wait -n "$XRAY_PID" "$NGINX_PID"
cleanup
