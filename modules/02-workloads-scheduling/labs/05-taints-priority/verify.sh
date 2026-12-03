#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(cat "$CKA_SESSION/w05-node" 2>/dev/null || first_worker)
# every toleration of gpu-job as key=value:effect, one per line
tol() { kubectl -n w05 get pod gpu-job -o jsonpath='{range .spec.tolerations[*]}{.key}={.value}:{.effect}{"\n"}{end}' 2>/dev/null; }
check "gpu-job tolerates dedicated=gpu:NoSchedule" sh -c "$(declare -f tol); tol | grep -qx 'dedicated=gpu:NoSchedule'"
check_eq "gpu-job pinned with nodeSelector to $W" "$(kj -n w05 pod gpu-job '{.spec.nodeSelector.kubernetes\.io/hostname}')" "$W"
# globalDefault false is often omitted from the object, so empty counts as false
check_eq "high-priority: 1000000, not global default" "$(kj priorityclass high-priority '{.value}/{.globalDefault}' | sed 's#/$#/false#')" "1000000/false"
check_eq "high-priority description" "$(kj priorityclass high-priority '{.description}')" "business critical"
check_eq "low-priority: 1000" "$(kj priorityclass low-priority '{.value}')" "1000"
check_retry "critical 2/2 ready" 60 deploy_ready w05 critical 2
check_eq "critical pods have priority 1000000" "$(kj -n w05 pods -l app=critical '{.items[0].spec.priority}')" "1000000"
# Q5
check "gpu-job also tolerates dedicated=gpu:NoExecute" sh -c "$(declare -f tol); tol | grep -qx 'dedicated=gpu:NoExecute'"
check_eq "gpu-job survived: Running on $W" "$(kj -n w05 pod gpu-job '{.status.phase}/{.spec.nodeName}')" "Running/$W"
check "w05-evicted.txt names visitor, not gpu-job" sh -c "grep -qx '[[:space:]]*visitor[[:space:]]*' '$CKA_ANS/w05-evicted.txt' && ! grep -q gpu-job '$CKA_ANS/w05-evicted.txt'"
check "visitor was evicted (pod gone, named in w05-evicted.txt)" sh -c "grep -q visitor '$CKA_ANS/w05-evicted.txt' && ! kubectl -n w05 get pod visitor >/dev/null 2>&1"
check "dedicated taint removed from $W" sh -c "! kubectl get node $W -o jsonpath='{.spec.taints[*].key}' | grep -qw dedicated"
verify_done
