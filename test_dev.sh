#!/bin/bash
set -eu

# Usage: ./test_dev.sh [ARCH] [VERSION] [IMAGE_NAME]
# Example: ./test_dev.sh amd64 beta-6.4.0.41 my-omada:test

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEV_DIR="${SCRIPT_DIR}/Omada Dev"
CONFIG_FILE="${DEV_DIR}/config.yaml"

# Detect Architecture
HOST_ARCH=$(uname -m)
case "${HOST_ARCH}" in
  x86_64)        DEFAULT_ARCH="amd64" ;;
  arm64|aarch64) DEFAULT_ARCH="aarch64" ;;
  *)             DEFAULT_ARCH="${HOST_ARCH}" ;;
esac

# Read defaults from Omada Dev/config.yaml
# shortcut: literals below are fallbacks only used if config.yaml is unreadable; update if the active Dev default changes.
DEFAULT_VERSION="$(sed -nE 's/^version:[[:space:]]*["'\'']?([^"'\''[:space:]]+)["'\'']?.*$/\1/p' "${CONFIG_FILE}" | head -n 1 | sed -E 's/-ha[0-9]+$//')"
DEFAULT_VERSION="${DEFAULT_VERSION:-beta-6.4.0.41}"

MANAGE_HTTP_PORT="${MANAGE_HTTP_PORT:-8088}"
MANAGE_HTTPS_PORT="${MANAGE_HTTPS_PORT:-8043}"
PORTAL_HTTP_PORT="${PORTAL_HTTP_PORT:-8088}"
PORTAL_HTTPS_PORT="${PORTAL_HTTPS_PORT:-8843}"

DEFAULT_UPGRADE_HTTPS_PORT="$(sed -nE 's/^[[:space:]]*upgrade_https_port:[[:space:]]*([0-9]+)[[:space:]]*$/\1/p' "${CONFIG_FILE}" | head -n 1)"
UPGRADE_HTTPS_PORT="${UPGRADE_HTTPS_PORT:-${DEFAULT_UPGRADE_HTTPS_PORT:-8044}}"

# Configuration
ARCH="${1:-${DEFAULT_ARCH}}"
VERSION="${2:-${DEFAULT_VERSION}}"
IMAGE_NAME="${3:-omada-dev:test}"

case "${ARCH}" in
  amd64|x86_64)
    ARCH="amd64"
    PLATFORM="linux/amd64"
    ;;
  arm64|aarch64)
    ARCH="aarch64"
    PLATFORM="linux/arm64"
    ;;
  # Cross-arch builds need qemu/binfmt registered on the host, or docker build fails.
  *)
    echo "ERROR: Unsupported architecture: ${ARCH} (supported: amd64, arm64, aarch64)" >&2
    exit 1
    ;;
esac

CONTAINER_NAME="omada-dev-test"
if [ "$(uname -s)" = "Darwin" ]; then
  # macOS container runtimes (e.g. Rancher Desktop) share $HOME by default, not /tmp.
  TEST_BASE_DIR="${TEST_BASE_DIR:-${HOME}/.cache/omada-dev-test}"
  mkdir -p "${TEST_BASE_DIR}"
else
  TEST_BASE_DIR="${TEST_BASE_DIR:-/tmp}"
fi
TEST_DIR="$(mktemp -d "${TEST_BASE_DIR}/omada_test_XXXXXX")"
cleanup() {
  if docker ps -q --filter "name=^/${CONTAINER_NAME}$" | grep -q .; then
    echo "Stopping container ${CONTAINER_NAME}..."
    docker stop "${CONTAINER_NAME}" >/dev/null 2>&1 || true
  fi
  if [ -n "${TEST_DIR:-}" ] && [ -d "${TEST_DIR}" ]; then
    echo "Cleaning up ${TEST_DIR}..."
    rm -rf "${TEST_DIR}" || echo "Warning: could not fully remove ${TEST_DIR}" >&2
  fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

echo "Usage: $0 [ARCH] [VERSION] [IMAGE_NAME]"
echo "  Current ARCH:               ${ARCH} (${PLATFORM})"
echo "  Current VERSION:            ${VERSION}"
echo "  Current UPGRADE_HTTPS_PORT: ${UPGRADE_HTTPS_PORT}"
echo "  Current IMAGE_NAME:         ${IMAGE_NAME}"
echo ""

echo "Building Docker image (Architecture: ${ARCH}, Platform: ${PLATFORM}, Version: ${VERSION})..."
# Note: We point to "Omada Dev" directory as context
docker build \
  --platform "${PLATFORM}" \
  --build-arg BUILD_ARCH="${ARCH}" \
  --build-arg INSTALL_VER="${VERSION}" \
  -t "${IMAGE_NAME}" \
  "${DEV_DIR}"

echo "Creating test environment at ${TEST_DIR}..."
mkdir -p "${TEST_DIR}/data"

# Create options.json
cat > "${TEST_DIR}/data/options.json" <<EOF
{
  "enable_hass_ssl": false,
  "certfile": "/ssl/fullchain.pem",
  "keyfile": "/ssl/privkey.pem",
  "manage_http_port": ${MANAGE_HTTP_PORT},
  "manage_https_port": ${MANAGE_HTTPS_PORT},
  "portal_http_port": ${PORTAL_HTTP_PORT},
  "portal_https_port": ${PORTAL_HTTPS_PORT},
  "upgrade_https_port": ${UPGRADE_HTTPS_PORT},
  "show_mongodb_logs": false,
  "show_server_logs": true
}
EOF

PORT_ARGS=(
  -p 29810-29816:29810-29816
  -p 29810-29816:29810-29816/udp
)
SEEN_PORTS=" "
for PORT in "${MANAGE_HTTPS_PORT}" "${MANAGE_HTTP_PORT}" "${PORTAL_HTTP_PORT}" "${PORTAL_HTTPS_PORT}" "${UPGRADE_HTTPS_PORT}"; do
  case "${SEEN_PORTS}" in
    *" ${PORT} "*) ;;
    *)
      PORT_ARGS+=(-p "${PORT}:${PORT}")
      SEEN_PORTS="${SEEN_PORTS}${PORT} "
      ;;
  esac
done

echo "Starting container..."
echo "Web UI will be available at https://localhost:${MANAGE_HTTPS_PORT}"
echo "Press Ctrl+C to stop."

docker run --rm \
  --platform "${PLATFORM}" \
  --name "${CONTAINER_NAME}" \
  -v "${TEST_DIR}/data:/data" \
  -v "${TEST_DIR}/data/options.json:/tmp/.bashio/addons.self.options.config.cache:ro" \
  "${PORT_ARGS[@]}" \
  "${IMAGE_NAME}" &
wait $!
