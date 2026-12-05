#!/bin/sh

PORT=""
if [ -f /opt/tplink/EAPController/properties/omada.properties ]; then
  PORT="$(sed -nE 's/^manage\.https\.port=([0-9]+)[[:space:]]*$/\1/p' /opt/tplink/EAPController/properties/omada.properties | head -n 1)"
fi
PORT="${PORT:-${MANAGE_HTTPS_PORT:-8043}}"

wget --quiet --tries=1 --no-check-certificate -O /dev/null --server-response --timeout=5 "https://127.0.0.1:${PORT}/api/info" || exit 1
