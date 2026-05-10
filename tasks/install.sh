#!/bin/bash

set -eo pipefail

apt update
apt install -y qemu-kvm libvirt-daemon-system libvirt-clients bridge-utils virtinst cloud-image-utils whois

systemctl enable --now libvirtd
virsh list --all
