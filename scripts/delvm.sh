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

remove() {
  sudo virsh destroy ${NAME,,} --graceful 2>/dev/null || true
  sudo virsh undefine ${NAME,,}
  sudo virsh pool-destroy ${NAME,,} 2>/dev/null || true
  sudo rm -rf $DOMAIN_DIR
  echo "${NAME,,} has been removed."
}

usage() {
  echo "Usage: $(basename $0) NAME"
  echo "Example: $(basename $0) myvm"
  exit 1
}

if [[ -z $1 ]]; then
  usage
else
  remove
fi

exit 0
