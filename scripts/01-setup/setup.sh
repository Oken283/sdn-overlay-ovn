#!/bin/bash
set -euo pipefail

NODE=$(hostname)
CENTRAL_IP="192.168.56.10"

case "$NODE" in
    central)
        ENCAP_IP="192.168.56.10"
        ;;
    host1)
        ENCAP_IP="192.168.56.11"
        ;;
    host2)
        ENCAP_IP="192.168.56.12"
        ;;
    *)
        echo "Invalid hostname: $NODE"
        exit 1
        ;;
esac

echo "Setting up OVN on $NODE"

sudo apt update

if [ "$NODE" = "central" ]; then
    sudo apt install -y ovn-central ovn-host \
        openvswitch-switch tcpdump

    sudo ovn-nbctl set-connection ptcp:6641:$CENTRAL_IP
    sudo ovn-sbctl set-connection ptcp:6642:$CENTRAL_IP
else
    sudo apt install -y ovn-host openvswitch-switch \
        tcpdump curl netcat-openbsd isc-dhcp-client python3
fi

sudo ovs-vsctl set open_vswitch . \
    external_ids:ovn-remote=tcp:$CENTRAL_IP:6642 \
    external_ids:ovn-encap-type=geneve \
    external_ids:ovn-encap-ip=$ENCAP_IP \
    external_ids:system-id=$NODE

sudo systemctl restart ovn-controller

echo "Setup completed on $NODE"