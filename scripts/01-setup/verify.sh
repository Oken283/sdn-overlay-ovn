#!/usr/bin/env bash
# Usage: sudo bash scripts/01-setup/verify.sh
set -euo pipefail
HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/../common/lab-env.sh"
require_root
NODE=$(hostname -s)
EXPECTED_IP=$(node_ip "$NODE")
check_underlay "$EXPECTED_IP"
check_identity "$NODE"
for unit in openvswitch-switch ovn-controller; do
    systemctl is-active "$unit"
done
wait_controller
hostname
ip -br a
ovs-vsctl --version
ovn-controller --version
ovs-vsctl --timeout=10 show
if [[ "$NODE" == central ]]; then
    systemctl is-active ovn-central
    echo '=== NB/SB listeners ==='
    listeners=$(ss -ltnp)
    for port in "$NB_PORT" "$SB_PORT"; do
        grep -F "0.0.0.0:$port " <<< "$listeners" || fail "Missing 0.0.0.0:$port listener."
    done
    echo '=== Chassis registration ==='
    ovn-sbctl --timeout=10 show
    for node in central host1 host2; do
        ip_addr=$(node_ip "$node")
        actual=$(ovn-sbctl --timeout=10 --bare --columns=chassis_name find Encap "ip=$ip_addr" type=geneve)
        [[ "$actual" == "$node" ]] || fail "Geneve endpoint $ip_addr belongs to '$actual', expected $node."
    done
    for peer in "$HOST1_IP" "$HOST2_IP"; do ping -c 3 -w 8 -W 2 "$peer"; done
else
    ping -c 3 -w 8 -W 2 "$CENTRAL_IP"
    if [[ "$NODE" == host1 ]]; then ping -c 3 -w 8 -W 2 "$HOST2_IP"; else ping -c 3 -w 8 -W 2 "$HOST1_IP"; fi
fi
printf 'Part 1 checks passed on %s.\n' "$NODE"
