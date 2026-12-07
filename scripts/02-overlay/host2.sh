#!/usr/bin/env bash
# Usage: sudo bash scripts/02-overlay/host2.sh [--repair]
set -euo pipefail
HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/../common/lab-env.sh"
require_root
require_node host2
[[ $# -eq 0 || ( $# -eq 1 && $1 == --repair ) ]] || fail 'Expected no arguments or --repair.'
exec bash "$HERE/../common/add-vm.sh" "$@" vm2 ls1-vm2 00:00:00:00:01:20 10.0.1.20/24 10.0.1.1
