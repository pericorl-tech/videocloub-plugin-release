#!/usr/bin/env bash
set -euo pipefail

REPO="pericorl-tech/videocloub-plugin-release"
VERSION="latest"
INSTALL_DIR="${HOME}/.local/bin"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --system) INSTALL_DIR="/usr/local/bin"; shift ;;
    --version) VERSION="${2:?falta versión}"; shift 2 ;;
    -h|--help) echo "Uso: $0 [--system] [--version vX.Y.Z]"; exit 0 ;;
    *) echo "Opción desconocida: $1" >&2; exit 2 ;;
  esac
done

case "$(uname -m)" in
  x86_64|amd64) ARCH="amd64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *) echo "Arquitectura no soportada: $(uname -m)" >&2; exit 1 ;;
esac

if [ "${VERSION}" = "latest" ]; then
  BASE_URL="https://github.com/${REPO}/releases/latest/download"
else
  BASE_URL="https://github.com/${REPO}/releases/download/${VERSION}"
fi

FILENAME="videocloud-p2p-daemon-linux-${ARCH}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

curl -fsSL "${BASE_URL}/SHA256SUMS.txt" -o "${TMP_DIR}/SHA256SUMS.txt"
curl -fsSL "${BASE_URL}/${FILENAME}" -o "${TMP_DIR}/${FILENAME}"

(
  cd "${TMP_DIR}"
  grep "  ${FILENAME}$" SHA256SUMS.txt | sha256sum -c -
)

mkdir -p "${INSTALL_DIR}"
install -m 0755 "${TMP_DIR}/${FILENAME}" "${INSTALL_DIR}/videocloud-p2p-daemon"
echo "Instalado correctamente en ${INSTALL_DIR}/videocloud-p2p-daemon"
