#!/usr/bin/env bash
# Usage: sudo bash scripts/02-overlay/host1.sh [--repair]
set -euo pipefail
HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/../common/lab-env.sh"
require_root
require_node host1
[[ $# -eq 0 || ( $# -eq 1 && $1 == --repair ) ]] || fail 'Expected no arguments or --repair.'
exec bash "$HERE/../common/add-vm.sh" "$@" vm1 ls1-vm1 00:00:00:00:01:10 10.0.1.10/24 10.0.1.1
