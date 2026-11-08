#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
for d in web reader cache; do check_retry "$d available" 45 deploy_ready t02 $d; done
check_eq "web liveness probe targets port 80" "$(kj -n t02 deploy web '{.spec.template.spec.containers[0].livenessProbe.httpGet.port}')" "80"
check "reader command unchanged" sh -c "kubectl -n t02 get deploy reader -o jsonpath='{.spec.template.spec.containers[0].command}' | grep -q '/config/app.conf'"
check "configmap reader-config has key app.conf" sh -c "kubectl -n t02 get cm reader-config -o jsonpath='{.data.app\.conf}' | grep -q ."
check_retry "reader logged config-loaded" 20 sh -c "kubectl -n t02 logs deploy/reader | grep -q config-loaded"
check_eq "cache memory limit 128Mi" "$(kj -n t02 deploy cache '{.spec.template.spec.containers[0].resources.limits.memory}')" "128Mi"
sleep 8
for d in web cache; do
  r1=$(kj -n t02 pods -l app=$d '{.items[0].status.containerStatuses[0].restartCount}'); sleep 6
  r2=$(kj -n t02 pods -l app=$d '{.items[0].status.containerStatuses[0].restartCount}')
  check_eq "$d stopped restarting" "$r2" "$r1"
done
check_eq "answer file: cache termination reason" "$(tr -d '[:space:]' < "$CKA_ANS/t02-cache-reason.txt" 2>/dev/null)" "OOMKilled"
verify_done
