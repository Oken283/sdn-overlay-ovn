#!/usr/bin/env bash
# Usage: sudo bash scripts/02-overlay/central.sh (central only)
# Reconcile only ls1 and its two workload ports. Do not remove later lab objects.
set -euo pipefail
HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/../common/lab-env.sh"
require_root
require_node central
check_underlay "$CENTRAL_IP"
check_identity central
# One transaction; --may-exist makes it safe to repeat on this topology.
ovn-nbctl --timeout=30 --wait=sb \
    -- --may-exist ls-add ls1 \
    -- --may-exist lsp-add ls1 ls1-vm1 \
    -- lsp-set-addresses ls1-vm1 '00:00:00:00:01:10 10.0.1.10' \
    -- lsp-set-port-security ls1-vm1 '00:00:00:00:01:10 10.0.1.10' \
    -- --may-exist lsp-add ls1 ls1-vm2 \
    -- lsp-set-addresses ls1-vm2 '00:00:00:00:01:20 10.0.1.20' \
    -- lsp-set-port-security ls1-vm2 '00:00:00:00:01:20 10.0.1.20' \
    -- sync
ovn-nbctl --timeout=10 show
