#!/usr/bin/env bash

set -e

CONFIG=/etc/kvm-bootstrap/config.env
if [[ ! -f "$CONFIG" ]]; then
  echo "!!! Config not found: $CONFIG — run kvm-bootstrap first !!!"
  exit 1
fi
source "$CONFIG"

NAME=$1
DOMAIN_DIR=${IMAGES_DIR}/${NAME,,}
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
DEST="${BACKUP_DIR}/${NAME,,}-${TIMESTAMP}"

backup() {
  sudo mkdir -p "$DEST"

  echo "Saving domain XML..."
  sudo virsh dumpxml ${NAME,,} | sudo tee "${DEST}/domain.xml" > /dev/null

  echo "Copying disk image (this may take a while)..."
  sudo cp "${DOMAIN_DIR}/disk0.qcow2" "${DEST}/disk0.qcow2"

  echo "Backup saved to: ${DEST}"
}

usage() {
  echo "Usage: $(basename $0) NAME"
  echo "Example: $(basename $0) myvm"
  exit 1
}

if [[ -z $1 ]]; then
  usage
else
  backup
fi

exit 0
