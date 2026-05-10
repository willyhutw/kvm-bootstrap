#!/bin/bash

set -eo pipefail

TMPXML=$(mktemp /tmp/br0-XXXXXX.xml)
trap 'rm -f "$TMPXML"' EXIT

cat > "$TMPXML" << 'EOF'
<network>
    <name>br0</name>
    <forward mode="bridge" />
    <bridge name="br0" />
</network>
EOF

if virsh net-info br0 &>/dev/null; then
  echo "KVM network 'br0' already exists, skipping."
else
  virsh net-define "$TMPXML"
  virsh net-start br0
  virsh net-autostart br0
  echo "KVM bridged network 'br0' created and set to autostart."
fi
