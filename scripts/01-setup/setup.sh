#!/usr/bin/env bash
# Usage: sudo bash scripts/01-setup/setup.sh
# Run central first, then host1 and host2. Requires existing hostname and IP.
# No VM, Netplan or logical network deletion is performed.
set -euo pipefail
HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/../common/lab-env.sh"
require_root
[[ $# -eq 0 ]] || fail 'Usage: sudo bash setup.sh'
NODE=$(hostname -s)
ENCAP_IP=$(node_ip "$NODE")
check_underlay "$ENCAP_IP"
printf 'Setting up %s (%s)\n' "$NODE" "$ENCAP_IP"

# Install missing packages only; avoid refreshing/upgrading a working lab.
packages=(ovn-host openvswitch-switch tcpdump iproute2 iputils-ping)
if [[ "$NODE" == central ]]; then
    packages+=(ovn-central)
else
    packages+=(curl netcat-openbsd isc-dhcp-client python3)
fi
missing=()
for pkg in "${packages[@]}"; do
    if [[ $(dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null || true) != 'install ok installed' ]]; then
        missing+=("$pkg")
    fi
done
if ((${#missing[@]})); then
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y "${missing[@]}"
fi
systemctl enable --now openvswitch-switch
if [[ "$NODE" == central ]]; then
    systemctl enable --now ovn-central
    # Match the assignment. Only use this on an isolated lab network.
    ovn-nbctl --timeout=15 set-connection "ptcp:$NB_PORT:0.0.0.0"
    ovn-sbctl --timeout=15 set-connection "ptcp:$SB_PORT:0.0.0.0"
fi

# Stop before changing chassis identity; OVS reads the file on startup.
current=$(ovs-vsctl --timeout=10 --if-exists get Open_vSwitch . external_ids:system-id | tr -d '"')
if [[ "$current" != "$NODE" ]]; then
    systemctl stop ovn-controller
fi
printf '%s\n' "$NODE" > /etc/openvswitch/system-id.conf
ovs-vsctl --timeout=15 set Open_vSwitch . \
    "external_ids:system-id=$NODE" \
    "external_ids:ovn-remote=tcp:$CENTRAL_IP:$SB_PORT" \
    external_ids:ovn-encap-type=geneve \
    "external_ids:ovn-encap-ip=$ENCAP_IP"
systemctl enable --now ovn-controller
check_identity "$NODE"
wait_controller
printf 'Local setup done on %s. Run verify.sh; central must confirm all chassis.\n' "$NODE"
