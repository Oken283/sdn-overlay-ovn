#!/bin/bash
set -e

echo "=== Hostname ==="
hostname

echo "=== Network interfaces ==="
ip -br a

echo "=== Service status ==="
systemctl is-active openvswitch-switch
systemctl is-active ovn-controller

echo "=== Open vSwitch ==="
sudo ovs-vsctl show

if [ "$(hostname)" = "central" ]; then
    echo "=== Database listeners ==="
    sudo ss -ltnp | grep -E '6641|6642'

    echo "=== OVN chassis ==="
    sudo ovn-sbctl show
fi