#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
wait_for 60 sh -c "kubectl -n t03 get pod -l app=worker -o jsonpath='{.items[0].status.initContainerStatuses[0].state.waiting.reason}' | grep -q Image"
kubectl -n t03 get pod -l app=worker -o jsonpath='{.items[0].status.initContainerStatuses[0].state.waiting.reason}' > "$CKA_ANS/t03-reason.txt"
kubectl -n t03 set image deploy/frontend nginx=nginx:1.30-alpine >/dev/null
kubectl -n t03 set image deploy/backend httpd=httpd:2.4-alpine >/dev/null
kubectl -n t03 set image deploy/worker wait=busybox:1.37 >/dev/null
for d in frontend backend worker; do wait_deploy t03 $d 120; done
