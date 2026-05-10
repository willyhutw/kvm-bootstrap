#!/bin/bash

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${SCRIPT_DIR}/config.env"

ENVRC="${SCRIPT_DIR}/.envrc"
if [[ ! -f "$ENVRC" ]]; then
  echo "!!! .envrc not found — copy .envrc.example to .envrc and fill in VM_SSH_KEY and VM_USER_PASSWD !!!"
  exit 1
fi
source "$ENVRC"

mkdir -p /etc/kvm-bootstrap
cat > /etc/kvm-bootstrap/config.env << EOF
IFACE=${IFACE}
BRIDGE_IP=${BRIDGE_IP}
BRIDGE_NETMASK=${BRIDGE_NETMASK}
GATEWAY=${GATEWAY}
DNS=${DNS}
VM_USER=${VM_USER}
VM_SSH_KEY="${VM_SSH_KEY}"
VM_USER_PASSWD="${VM_USER_PASSWD}"
IMAGES_DIR=${IMAGES_DIR}
BACKUP_DIR=${BACKUP_DIR}
DEBIAN_IMAGE_NAME=${DEBIAN_IMAGE_NAME}
UBUNTU_IMAGE_NAME=${UBUNTU_IMAGE_NAME}
EOF
chmod 600 /etc/kvm-bootstrap/config.env
echo "Installed: /etc/kvm-bootstrap/config.env"

for script in newvm delvm backupvm restorevm; do
  src="${SCRIPT_DIR}/scripts/${script}.sh"
  dest="/usr/local/bin/${script}"
  install -m 755 "$src" "$dest"
  echo "Installed: $dest"
done
