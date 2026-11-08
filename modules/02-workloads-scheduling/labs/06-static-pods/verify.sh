#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
N=$(cat "$CKA_SESSION/w06-node" 2>/dev/null || first_worker)
p=$(nexec "$N" "awk '/staticPodPath:/{print \$2}' /var/lib/kubelet/config.yaml" 2>/dev/null | tail -1)
check_eq "w06-path.txt" "$(tr -d '[:space:]' < "$CKA_ANS/w06-path.txt" 2>/dev/null | sed 's#/$##')" "${p%/}"
check "manifest static-web.yaml exists on $N" nexec "$N" "test -f $p/static-web.yaml"
check_retry "mirror pod static-web-$N Running" 60 sh -c "[ \"\$(kubectl get pod static-web-$N -o jsonpath='{.status.phase}')\" = Running ]"
check_eq "mirror pod is owned by the node (static pod)" "$(kj pod "static-web-$N" '{.metadata.ownerReferences[0].kind}')" "Node"
check_eq "image + label" "$(kj pod "static-web-$N" '{.spec.containers[0].image}/{.metadata.labels.cka-tutor}')" "nginx:1.30-alpine/w06"
check_eq "w06-mirror.txt" "$(tr -d '[:space:]' < "$CKA_ANS/w06-mirror.txt" 2>/dev/null)" "static-web-$N"
verify_done
