# KVM Bootstrap

One-command KVM setup on a fresh Debian machine. Installs packages, configures bridge networking, sets up the KVM bridge network, downloads cloud images, and installs VM management scripts system-wide.

## Prerequisites

- Fresh Debian 12+ install
- Root or sudo access
- Internet connection (for package install and image download)

## Configuration

Edit `config.env` with your network and user settings:

```bash
IFACE=enp3s0          # Physical network interface (check with: ip -br link)
BRIDGE_IP=192.168.12.11
GATEWAY=192.168.12.1
DNS=192.168.12.1
VM_USER=willyhu
```

Copy `.envrc.example` to `.envrc` and fill in your credentials:

```bash
cp .envrc.example .envrc
direnv allow
```

```bash
export VM_SSH_KEY="ssh-ed25519 AAAA..."
# Generate with: mkpasswd --method=SHA-512 --rounds=4096
export VM_USER_PASSWD="\$6\$rounds=4096\$..."
```


## Usage

```bash
# Run all tasks (recommended for a fresh machine)
sudo ./run.sh

# Or run individual tasks
sudo ./run.sh --task install      # Install KVM packages
sudo ./run.sh --task network      # Configure bridge network
sudo ./run.sh --task kvm-network  # Create KVM br0 network
sudo ./run.sh --task images       # Download Debian/Ubuntu cloud images
sudo ./run.sh --task scripts      # Install VM scripts to /usr/local/bin
```

## VM Management

After bootstrap, the following commands are available system-wide:

### Create a VM

```bash
sudo newvm NAME RAM_MB DISK_GB IP_ADDR OS
# Example:
sudo newvm myvm 2048 20 192.168.12.100 debian

# Provision multiple VMs at once
for i in 0 1 2; do sudo newvm myvm-${i} 2048 20 192.168.12.10${i} debian; done
```

### Delete a VM

```bash
sudo delvm NAME
# Example:
sudo delvm myvm
```

### Backup a VM

```bash
sudo backupvm NAME
# Example:
sudo backupvm myvm
# Backup saved to /var/lib/libvirt/backups/myvm-YYYYMMDD-HHMMSS/
```

### Restore a VM

```bash
sudo restorevm NAME BACKUP_PATH
# Example:
sudo restorevm myvm /var/lib/libvirt/backups/myvm-20260501-120000
```

## Project Structure

```
kvm-bootstrap/
├── config.env              # Network settings, VM user, image URLs
├── run.sh                  # Entry point
├── tasks/
│   ├── install.sh          # apt install KVM packages
│   ├── network.sh          # Configure /etc/network/interfaces + dhcpcd
│   ├── kvm-network.sh      # virsh net-define br0
│   ├── images.sh           # Download cloud images to templates/
│   └── scripts.sh          # Install VM scripts to /usr/local/bin/
└── scripts/
    ├── newvm.sh            # Create a VM from cloud image
    ├── delvm.sh            # Delete a VM and its disk
    ├── backupvm.sh         # Backup VM disk + XML
    └── restorevm.sh        # Restore VM from backup
```
