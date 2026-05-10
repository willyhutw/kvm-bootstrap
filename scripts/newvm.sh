#!/usr/bin/env bash

set -e

CONFIG=/etc/kvm-bootstrap/config.env
if [[ ! -f "$CONFIG" ]]; then
  echo "!!! Config not found: $CONFIG — run kvm-bootstrap first !!!"
  exit 1
fi
source "$CONFIG"

NAME=$1
RAM_SIZE=$2
DISK_SIZE=$3
IP_ADDR=$4
OS=$5

TMPL_DIR=${IMAGES_DIR}/templates
DOMAIN_DIR=${IMAGES_DIR}/${NAME,,}

case ${OS^^} in
    DEBIAN)
        DOMAIN_OS=debian13
        DOMAIN_TEMPLATE=${TMPL_DIR}/${DEBIAN_IMAGE_NAME}
    ;;
    UBUNTU)
        DOMAIN_OS=ubuntu24.04
        DOMAIN_TEMPLATE=${TMPL_DIR}/${UBUNTU_IMAGE_NAME}
    ;;
    *)
        DOMAIN_OS=debian13
        DOMAIN_TEMPLATE=${TMPL_DIR}/${DEBIAN_IMAGE_NAME}
    ;;
esac

init() {
    sudo mkdir -p ${DOMAIN_DIR}
}

convert() {
    sudo qemu-img convert -q -f qcow2 -O qcow2 ${DOMAIN_TEMPLATE} ${DOMAIN_DIR}/disk0.qcow2
}

resize() {
    sudo qemu-img resize -q ${DOMAIN_DIR}/disk0.qcow2 ${DISK_SIZE}G
}

cloudinit() {
    sudo tee ${DOMAIN_DIR}/userdata.yaml > /dev/null << EOF
#cloud-config
users:
  - default
  - name: ${VM_USER}
    groups: adm
    sudo: ALL=(ALL) NOPASSWD:ALL
    shell: /usr/bin/bash
    lock_passwd: false
    passwd: ${VM_USER_PASSWD}
    ssh_authorized_keys:
      - ${VM_SSH_KEY}
preserve_hostname: false
hostname: ${NAME,,}
EOF

    sudo tee ${DOMAIN_DIR}/network.yaml > /dev/null << EOF
network:
  version: 2
  ethernets:
    enp1s0:
      dhcp4: no
      addresses:
        - ${IP_ADDR}/24
      routes:
        - to: default
          via: ${GATEWAY}
      nameservers:
        addresses:
          - ${DNS}
EOF

    sudo cloud-localds \
        ${DOMAIN_DIR}/cloudinit.iso \
        ${DOMAIN_DIR}/userdata.yaml \
        --network-config=${DOMAIN_DIR}/network.yaml
}

provision() {
    sudo virt-install \
        --virt-type kvm \
        --name ${NAME,,} \
        --os-variant ${DOMAIN_OS} \
        --vcpus 2 \
        --memory ${RAM_SIZE} \
        --disk ${DOMAIN_DIR}/cloudinit.iso,device=cdrom \
        --disk ${DOMAIN_DIR}/disk0.qcow2,device=disk,bus=virtio \
        --network network=br0,model=virtio \
        --graphics vnc \
        --autostart \
        --noautoconsole \
        --import
    echo "${NAME,,} has been provisioned."
}

usage() {
  echo "Usage: $(basename $0) NAME RAM_SIZE(MB) DISK_SIZE(GB) IP_ADDR OS"
  echo "Example: $(basename $0) myvm 4096 16 192.168.12.111 [debian|ubuntu]"
  exit 1
}

if [[ -z $1 || -z $2 || -z $3 || -z $4 || -z $5 ]]; then
  usage
else
  init
  convert
  resize
  cloudinit
  provision
fi

exit 0
