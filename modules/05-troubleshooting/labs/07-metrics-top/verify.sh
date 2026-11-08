#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
check "metrics-server has no wrong --kubelet-port" sh -c "! kubectl -n kube-system get deploy metrics-server -o jsonpath='{.spec.template.spec.containers[0].args}' | grep -q kubelet-port=10251"
check_retry "APIService v1beta1.metrics.k8s.io Available" 60 sh -c "[ \"\$(kubectl get apiservice v1beta1.metrics.k8s.io -o jsonpath='{.status.conditions[?(@.type==\"Available\")].status}')\" = True ]"
check_retry "kubectl top nodes works" 60 kubectl top nodes
check_eq "top CPU pod in t07" "$(tr -d '[:space:]' < "$CKA_ANS/t07-top-pod.txt" 2>/dev/null)" "burner"
check_eq "top memory container in duo" "$(tr -d '[:space:]' < "$CKA_ANS/t07-container.txt" 2>/dev/null)" "hog"
f="$CKA_ANS/t07-nodes.txt"; ok=1
for n in $(kubectl get nodes -o name | sed 's#node/##'); do grep -q "^$n " "$f" 2>/dev/null || ok=0; done
check "t07-nodes.txt has kubectl top nodes output for all nodes" sh -c "[ $ok = 1 ] && grep -q 'CPU' '$f'"
verify_done
