#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(cat "$CKA_SESSION/t10-node" 2>/dev/null || first_worker)
check_retry "node $W Ready" 60 node_ready "$W"
check_eq "containerd enabled+active" "$(nexec "$W" 'echo $(systemctl is-enabled containerd) $(systemctl is-active containerd)' 2>/dev/null)" "enabled active"
check_eq "kubelet enabled+active" "$(nexec "$W" 'echo $(systemctl is-enabled kubelet) $(systemctl is-active kubelet)' 2>/dev/null)" "enabled active"
check_retry "pod t10/pinned Running" 60 sh -c "[ \"\$(kubectl -n t10 get pod pinned -o jsonpath='{.status.phase}')\" = Running ]"
verify_done
