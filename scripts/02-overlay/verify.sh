#!/usr/bin/env bash
# Usage: sudo bash scripts/02-overlay/verify.sh
# Run on central, then each host after both workloads have been restored.
set -euo pipefail
HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/../common/lab-env.sh"
require_root
NODE=$(hostname -s)
check_underlay "$(node_ip "$NODE")"
check_identity "$NODE"
wait_controller
case "$NODE" in
    central)
        ovn-nbctl --timeout=10 show
        echo '=== Waiting for both correct port bindings ==='
        # Verify chassis UUIDs instead of just checking whether a port is up.
        ready=0
        for ((i=0; i<30; i++)); do
            ready=1
            for idx in 1 2; do
                expected=$(ovn-sbctl --timeout=5 --bare --columns=_uuid find Chassis "name=host$idx")
                actual=$(ovn-sbctl --timeout=5 --bare --columns=chassis find Port_Binding "logical_port=ls1-vm$idx" | tr -d '[]"[:space:]')
                up=$(ovn-sbctl --timeout=5 --bare --columns=up find Port_Binding "logical_port=ls1-vm$idx" | tr -d '[]"[:space:]')
                if [[ -z "$expected" || "$actual" != "$expected" || "$up" != true ]]; then ready=0; fi
            done
            ((ready)) && break
            sleep 1
        done
        ovn-sbctl --timeout=10 show
        ovn-sbctl --timeout=10 --columns=logical_port,chassis,up,tunnel_key list Port_Binding
        ((ready)) || fail 'vm1/vm2 bindings are not ready or bound to the wrong chassis.'
        ovn-sbctl --timeout=10 --columns=external_ids,tunnel_key list Datapath_Binding
        ;;
    host1|host2)
        if [[ "$NODE" == host1 ]]; then vm=vm1; peer=10.0.1.20; else vm=vm2; peer=10.0.1.10; fi
        ip -n "$vm" -br a
        ip -n "$vm" route
        ovs-vsctl --timeout=10 --columns=name,type,ofport,error,external_ids list Interface "$vm"
        ip netns exec "$vm" ping -c 5 -w 12 -W 2 "$peer"
        ;;
esac
printf 'Part 2 checks passed on %s.\n' "$NODE"
