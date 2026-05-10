#!/bin/bash

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${SCRIPT_DIR}/config.env"

INTERFACES_FILE=/etc/network/interfaces

cat > "$INTERFACES_FILE" << EOF
auto lo
iface lo inet loopback

allow-hotplug ${IFACE}
iface ${IFACE} inet manual

auto br0
iface br0 inet static
  bridge_ports ${IFACE}
  address ${BRIDGE_IP}
  netmask ${BRIDGE_NETMASK}
  gateway ${GATEWAY}
  dns-nameservers ${DNS}
EOF

echo "Written ${INTERFACES_FILE}"

# Prevent dhcpcd from managing the bridge slave and bridge (if dhcpcd is present)
if systemctl is-active --quiet dhcpcd 2>/dev/null; then
  DHCPCD_CONF=/etc/dhcpcd.conf
  DENY_LINE="denyinterfaces ${IFACE} br0"
  if ! grep -qF "$DENY_LINE" "$DHCPCD_CONF" 2>/dev/null; then
    echo "$DENY_LINE" >> "$DHCPCD_CONF"
    echo "Updated ${DHCPCD_CONF}"
  fi

  RESOLV_TAIL=/etc/resolv.conf.tail
  if ! grep -qF "nameserver ${DNS}" "$RESOLV_TAIL" 2>/dev/null; then
    echo "nameserver ${DNS}" >> "$RESOLV_TAIL"
    echo "Updated ${RESOLV_TAIL}"
  fi
fi

systemctl restart networking.service
echo "Network configured. Bridge br0 -> ${IFACE} @ ${BRIDGE_IP}"
