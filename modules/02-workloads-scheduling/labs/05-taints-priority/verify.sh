#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(cat "$CKA_SESSION/w05-node" 2>/dev/null || first_worker)
check_eq "gpu-job tolerates dedicated=gpu:NoSchedule" "$(kj -n w05 pod gpu-job '{.spec.tolerations[?(@.key=="dedicated")].value}/{.spec.tolerations[?(@.key=="dedicated")].effect}')" "gpu/NoSchedule"
check_eq "gpu-job pinned with nodeSelector to $W" "$(kj -n w05 pod gpu-job '{.spec.nodeSelector.kubernetes\.io/hostname}')" "$W"
check_eq "gpu-job Running on $W" "$(kj -n w05 pod gpu-job '{.status.phase}/{.spec.nodeName}')" "Running/$W"
check_eq "high-priority: 1000000, not global default" "$(kj priorityclass high-priority '{.value}/{.globalDefault}')" "1000000/false"
check_eq "high-priority description" "$(kj priorityclass high-priority '{.description}')" "business critical"
check_eq "low-priority: 1000" "$(kj priorityclass low-priority '{.value}')" "1000"
check_retry "critical 2/2 ready" 60 deploy_ready w05 critical 2
check_eq "critical pods have priority 1000000" "$(kj -n w05 pods -l app=critical '{.items[0].spec.priority}')" "1000000"
check "dedicated taint removed from $W" sh -c "! kubectl get node $W -o jsonpath='{.spec.taints[*].key}' | grep -qw dedicated"
check_eq "w05-effect.txt" "$(tr -d '[:space:]' < "$CKA_ANS/w05-effect.txt" 2>/dev/null)" "NoExecute"
verify_done
