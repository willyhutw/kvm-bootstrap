#!/usr/bin/env bash

set -e

CONFIG=/etc/kvm-bootstrap/config.env
if [[ ! -f "$CONFIG" ]]; then
  echo "!!! Config not found: $CONFIG — run kvm-bootstrap first !!!"
  exit 1
fi
source "$CONFIG"

NAME=$1
BACKUP_PATH=$2
DOMAIN_DIR=${IMAGES_DIR}/${NAME,,}

restore() {
  if [[ ! -f "${BACKUP_PATH}/domain.xml" || ! -f "${BACKUP_PATH}/disk0.qcow2" ]]; then
    echo "!!! Backup at '${BACKUP_PATH}' is missing domain.xml or disk0.qcow2 !!!"
    exit 1
  fi

  if virsh dominfo ${NAME,,} &>/dev/null; then
    echo "!!! Domain '${NAME,,}' already exists. Run delvm first. !!!"
    exit 1
  fi

  sudo mkdir -p "$DOMAIN_DIR"

  echo "Restoring disk image (this may take a while)..."
  sudo cp "${BACKUP_PATH}/disk0.qcow2" "${DOMAIN_DIR}/disk0.qcow2"

  echo "Defining domain from XML..."
  sudo virsh define "${BACKUP_PATH}/domain.xml"
  sudo virsh autostart ${NAME,,}
  sudo virsh start ${NAME,,}

  echo "${NAME,,} has been restored and started."
}

usage() {
  echo "Usage: $(basename $0) NAME BACKUP_PATH"
  echo "Example: $(basename $0) myvm /var/lib/libvirt/backups/myvm-20260501-120000"
  exit 1
}

if [[ -z $1 || -z $2 ]]; then
  usage
else
  restore
fi

exit 0
