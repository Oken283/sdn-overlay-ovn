#!/usr/bin/env bash
# sudo bash add-vm.sh [--repair] NAME LPORT MAC IP/PREFIX|dhcp [GATEWAY]
# Reuse an existing namespace and OVS internal port; restore a lost namespace
# after reboot. --repair permits replacing ONLY an unusable, matching OVS port
# after checking that its Linux device is not in root or any named namespace.
# DHCP mode does not start a DHCP client or remove any existing lease.
set -euo pipefail
HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/lab-env.sh"
require_root
REPAIR=0
if [[ ${1:-} == --repair ]]; then REPAIR=1; shift; fi
[[ $# -ge 4 && $# -le 5 ]] || fail 'Usage: add-vm.sh [--repair] NAME LPORT MAC IP/PREFIX|dhcp [GATEWAY]'
NAME=$1 LPORT=$2 MAC=${3,,} IP=$4 GW=${5:-}
[[ "$NAME" =~ ^[a-zA-Z0-9][a-zA-Z0-9_-]{0,14}$ && "$NAME" != "$BRIDGE" ]] || fail 'Invalid workload/interface name.'
[[ "$LPORT" =~ ^[a-zA-Z0-9_.-]+$ ]] || fail 'Invalid logical port name.'
[[ "$MAC" =~ ^([0-9a-f]{2}:){5}[0-9a-f]{2}$ ]] || fail 'Invalid MAC address.'
# Lab is IPv4. Validate arguments before creating network objects.
valid_ipv4() {
    local a b c d octet
    [[ "$1" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]] || return 1
    IFS=. read -r a b c d <<< "$1"
    for octet in "$a" "$b" "$c" "$d"; do ((10#$octet <= 255)) || return 1; done
}
if [[ "$IP" != dhcp ]]; then
    [[ "$IP" == */* ]] || fail 'Static address needs a prefix, e.g. 10.0.1.10/24.'
    prefix=${IP##*/}
    valid_ipv4 "${IP%/*}" && [[ "$prefix" =~ ^[0-9]{1,2}$ ]] && ((10#$prefix <= 32)) || fail 'Invalid IPv4 address/prefix.'
    if [[ -n "$GW" ]]; then valid_ipv4 "$GW" || fail 'Invalid IPv4 gateway.'; fi
else
    [[ -z "$GW" ]] || fail 'DHCP supplies its own gateway.'
fi
NODE=$(hostname -s)
[[ "$NODE" == host1 || "$NODE" == host2 ]] || fail 'Workloads belong on host1 or host2 in this lab.'
check_underlay "$(node_ip "$NODE")"
check_identity "$NODE"
wait_controller

ovs() { ovs-vsctl --timeout=15 "$@"; }
ns_exists() { ip netns list | awk -v n="$NAME" '$1 == n {found=1} END {exit !found}'; }
ns_link() { ns_exists && ip -n "$NAME" link show dev "$NAME" >/dev/null 2>&1; }
root_link() { ip link show dev "$NAME" >/dev/null 2>&1; }
check_other_namespaces() {
    local ns rest
    while read -r ns rest; do
        [[ -z "$ns" || "$ns" == "$NAME" ]] && continue
        if ip -n "$ns" link show dev "$NAME" >/dev/null 2>&1; then
            fail "Interface $NAME also exists in namespace $ns; refusing to modify it."
        fi
    done < <(ip netns list)
}
# Only one interface on this host may claim a logical port.
matching=$(ovs --bare --columns=name find Interface "external_ids:iface-id=$LPORT")
while IFS= read -r iface; do
    [[ -z "$iface" || "$iface" == "$NAME" ]] || fail "Duplicate iface-id $LPORT on $iface. Inspect and remove only the erroneous port."
done <<< "$matching"

existing=$(ovs --bare --columns=name find Interface "name=$NAME")
if [[ -n "$existing" ]]; then
    [[ "$existing" == "$NAME" ]] || fail "Ambiguous OVS interface $NAME."
    [[ $(ovs iface-to-br "$NAME") == "$BRIDGE" ]] || fail "$NAME belongs to a different bridge."
    [[ $(ovs port-to-br "$NAME") == "$BRIDGE" ]] || fail "$NAME is not a simple port on $BRIDGE."
    [[ $(ovs get Interface "$NAME" type | tr -d '"') == internal ]] || fail "$NAME is not an internal port."
    iface_id=$(ovs --if-exists get Interface "$NAME" external_ids:iface-id | tr -d '"')
    [[ "$iface_id" == "$LPORT" ]] || fail "Unexpected iface-id '$iface_id' on $NAME. Not changing an unknown port."
else
    if root_link || ns_link; then fail "Linux interface $NAME exists without the expected OVS port. Inspect before modifying."; fi
fi
check_other_namespaces
if root_link && ns_link; then fail "Interface $NAME exists in both root and target namespace."; fi

# Reuse existing namespace (do not delete it, even in --repair mode).
if ! ns_exists; then ip netns add "$NAME"; fi
ip -n "$NAME" link set dev lo up

if [[ -z "$existing" ]]; then
    ovs add-port "$BRIDGE" "$NAME" -- set Interface "$NAME" type=internal "external_ids:iface-id=$LPORT"
fi
# A reboot normally recreates a persistent internal port in the root namespace.
# If it is already in its workload namespace, leave it there.
if ! ns_link; then
    for ((i=0; i<5; i++)); do
        root_link && break
        sleep 1
    done
    if ! root_link; then
        ((REPAIR == 1)) || fail "OVS port exists but $NAME is absent from Linux. Retry with --repair after inspecting ovs-vsctl show."
        check_other_namespaces
        ns_link && fail 'Device appeared in namespace; retry without --repair.'
        # Explicit repair only; never delete the namespace or other lab ports.
        ovs --if-exists del-port "$BRIDGE" "$NAME"
        ovs add-port "$BRIDGE" "$NAME" -- set Interface "$NAME" type=internal "external_ids:iface-id=$LPORT"
        root_link || fail "OVS could not recreate $NAME. Check ovs-vswitchd.log."
    fi
    ip link set dev "$NAME" netns "$NAME"
fi
current_mac=$(ip -n "$NAME" -o link show dev "$NAME" | awk '{for(i=1;i<NF;i++) if($i=="link/ether"){print $(i+1);exit}}')
if [[ "$current_mac" != "$MAC" ]]; then
    ip -n "$NAME" link set dev "$NAME" down
    ip -n "$NAME" link set dev "$NAME" address "$MAC"
fi
ip -n "$NAME" link set dev "$NAME" mtu "$LAB_MTU" up
if [[ "$IP" != dhcp ]]; then
    ip -n "$NAME" -4 addr replace "$IP" dev "$NAME"
    if [[ -n "$GW" ]]; then ip -n "$NAME" -4 route replace default via "$GW" dev "$NAME"; fi
fi
ofport=$(ovs get Interface "$NAME" ofport)
[[ "$ofport" =~ ^[0-9]+$ ]] && ((ofport > 0)) || fail "OVS ofport is $ofport. Inspect the interface and logs."
ip -n "$NAME" -br a
ip -n "$NAME" route
printf 'Workload %s ready locally (iface-id=%s, ofport=%s). Verify binding on central.\n' "$NAME" "$LPORT" "$ofport"
