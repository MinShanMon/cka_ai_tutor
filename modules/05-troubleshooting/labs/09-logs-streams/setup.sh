#!/usr/bin/env bash
# A multi-container pod with a log sidecar and a crashing pod, both pinned to one node.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns t09
rm -f "${CKA_ANS:?}"/t09-*
N=$(first_worker); [ -n "$N" ] || N=$(control_plane_node)
"$CKA_ROOT/scripts/components/node-tools.sh" "$N" >/dev/null
nexec "$N" 'mkdir -p /root/cka-answers && rm -f /root/cka-answers/t09-*'
kubectl -n t09 apply -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata: {name: multi}
spec:
  nodeName: $N
  volumes: [{name: logs, emptyDir: {}}]
  containers:
  - name: app
    image: $IMG_BUSYBOX
    command: ["sh","-c","i=0; while true; do i=\$((i+1)); echo \"INFO request \$i ok\" | tee -a /var/log/app/app.log; if [ \$((i%5)) -eq 0 ]; then echo \"ERROR upstream timeout req=\$i\" | tee -a /var/log/app/app.log >&2; fi; sleep 1; done"]
    volumeMounts: [{name: logs, mountPath: /var/log/app}]
  - name: sidecar
    image: $IMG_BUSYBOX
    command: ["sh","-c","touch /var/log/app/app.log; tail -F /var/log/app/app.log"]
    volumeMounts: [{name: logs, mountPath: /var/log/app}]
---
apiVersion: v1
kind: Pod
metadata: {name: crasher}
spec:
  nodeName: $N
  containers:
  - name: crasher
    image: $IMG_BUSYBOX
    command: ["sh","-c","echo boot sequence start; echo 'FATAL: license key CKA-7731 expired'; sleep 2; exit 3"]
YAML
kubectl -n t09 wait --for=condition=Ready pod/multi --timeout=90s >/dev/null
wait_for 60 sh -c "[ \"\$(kubectl -n t09 get pod crasher -o jsonpath='{.status.containerStatuses[0].restartCount}')\" -ge 1 ]"
info "pods multi and crasher run on node $N"
