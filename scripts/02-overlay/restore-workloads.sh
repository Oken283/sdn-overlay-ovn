#!/usr/bin/env bash
# Usage: sudo bash scripts/02-overlay/restore-workloads.sh [--repair]
# On each workload host after reboot. No apt install, no central DB changes.
set -euo pipefail
HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/../common/lab-env.sh"
require_root
[[ $# -eq 0 || ( $# -eq 1 && $1 == --repair ) ]] || fail 'Expected no arguments or --repair.'
case $(hostname -s) in
    host1) exec bash "$HERE/host1.sh" "$@" ;;
    host2) exec bash "$HERE/host2.sh" "$@" ;;
    central) fail 'No vm1/vm2 workloads on central. Run central.sh only if ls1 is missing.' ;;
    *) fail 'Unknown host.' ;;
esac
