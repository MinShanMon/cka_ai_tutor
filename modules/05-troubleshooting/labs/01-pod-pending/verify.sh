#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(control_plane_node)
check_retry "api deployment available" 30 deploy_ready t01 api
check_eq "api cpu request is 100m" "$(kj -n t01 deploy api '{.spec.template.spec.containers[0].resources.requests.cpu}')" "100m"
check_eq "api memory request still 64Mi" "$(kj -n t01 deploy api '{.spec.template.spec.containers[0].resources.requests.memory}')" "64Mi"
check_retry "web deployment available" 30 deploy_ready t01 web
check_eq "web nodeSelector unchanged" "$(kj -n t01 deploy web '{.spec.template.spec.nodeSelector.disktype}')" "ssd"
wn=$(kj -n t01 pods -l app=web '{.items[0].spec.nodeName}')
if [ "$(worker_count)" -ge 1 ]; then
  check "web runs on a worker, not the control plane" test -n "$wn" -a "$wn" != "$CP"
fi
check_eq "PVC cache-data Bound" "$(kj -n t01 pvc cache-data '{.status.phase}')" "Bound"
check "PVC uses an existing StorageClass" kubectl get sc "$(kj -n t01 pvc cache-data '{.spec.storageClassName}')"
check_retry "cache deployment available" 30 deploy_ready t01 cache
verify_done
