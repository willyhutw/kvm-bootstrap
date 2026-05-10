#!/bin/bash

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${SCRIPT_DIR}/config.env"

TMPL_DIR="${IMAGES_DIR}/templates"
mkdir -p "$TMPL_DIR"
chmod 755 -R "$IMAGES_DIR"

download() {
  local url="$1"
  local dest="$2"
  if [[ -f "$dest" ]]; then
    echo "Already exists, skipping: $dest"
  else
    echo "Downloading: $url"
    wget -q --show-progress -O "$dest" "$url"
    echo "Saved: $dest"
  fi
}

download "$DEBIAN_IMAGE_URL" "${TMPL_DIR}/${DEBIAN_IMAGE_NAME}"
download "$UBUNTU_IMAGE_URL" "${TMPL_DIR}/${UBUNTU_IMAGE_NAME}"
