#!/bin/bash

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

mkdir -p /etc/kvm-bootstrap
install -m 644 "${SCRIPT_DIR}/config.env" /etc/kvm-bootstrap/config.env
echo "Installed: /etc/kvm-bootstrap/config.env"

for script in newvm delvm backupvm restorevm; do
  src="${SCRIPT_DIR}/scripts/${script}.sh"
  dest="/usr/local/bin/${script}"
  install -m 755 "$src" "$dest"
  echo "Installed: $dest"
done
