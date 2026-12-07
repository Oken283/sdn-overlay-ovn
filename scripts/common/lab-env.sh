#!/usr/bin/env bash
# Shared lab constants. Source this file; do not execute it directly.
CENTRAL_IP=192.168.56.10
HOST1_IP=192.168.56.11
HOST2_IP=192.168.56.12
NB_PORT=6641
SB_PORT=6642
LAB_MTU=1400
BRIDGE=br-int

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
require_root() { [[ $EUID -eq 0 ]] || fail 'Run with sudo bash.'; }
node_ip() {
    case "$1" in
        central) printf '%s\n' "$CENTRAL_IP" ;;
        host1) printf '%s\n' "$HOST1_IP" ;;
        host2) printf '%s\n' "$HOST2_IP" ;;
        *) fail "Unknown hostname: $1 (expected central, host1 or host2)" ;;
    esac
}
require_node() {
    local expected=$1 actual
    actual=$(hostname -s)
    [[ "$actual" == "$expected" ]] || fail "Run on $expected, not $actual."
}
check_underlay() {
    local expected_ip=$1
    ip -o -4 addr show | awk -v addr="$expected_ip/24" '$4 == addr {found=1} END {exit !found}' ||
        fail "Missing underlay IP $expected_ip/24. Check Netplan and VMnet1."
}
check_identity() {
    local expected=$1 current saved
    current=$(ovs-vsctl --timeout=10 get Open_vSwitch . external_ids:system-id | tr -d '"')
    saved=$(cat /etc/openvswitch/system-id.conf 2>/dev/null || true)
    [[ "$current" == "$expected" && "$saved" == "$expected" ]] ||
        fail "System ID mismatch: OVS=$current, file=$saved, expected=$expected. Run Part 1 setup or see handoff guide."
}
wait_controller() {
    local i status
    for ((i=0; i<30; i++)); do
        status=$(ovn-appctl -t ovn-controller connection-status 2>/dev/null || true)
        if [[ "$status" == connected ]] && ovs-vsctl --timeout=3 br-exists "$BRIDGE"; then
            return 0
        fi
        sleep 1
    done
    fail 'Controller not connected or br-int missing. Check ovn-controller.log.'
}
