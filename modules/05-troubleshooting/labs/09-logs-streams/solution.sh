#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
N=$(kj -n t09 pod multi '{.spec.nodeName}')
wait_for 30 sh -c "kubectl -n t09 logs multi -c sidecar | grep -q ERROR"
kubectl -n t09 logs crasher --previous > "$CKA_ANS/t09-previous.log"
kubectl -n t09 logs multi -c sidecar | grep ERROR > "$CKA_ANS/t09-errors.log"
nexec "$N" 'crictl ps --name app --pod "$(crictl pods --name multi --namespace t09 -q)" -q > /root/cka-answers/t09-container-id.txt
for i in $(seq 1 30); do journalctl -u kubelet --since "30 min ago" --no-pager | grep -i "back-off" | grep crasher | tail -1 > /root/cka-answers/t09-kubelet.log; [ -s /root/cka-answers/t09-kubelet.log ] && break; sleep 2; done'
