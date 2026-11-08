#!/usr/bin/env bash
# Workloads that make draining a node non-trivial: a PDB, a bare pod, an emptyDir pod.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(first_worker); [ -n "$W" ] || die "this lab needs a worker node"
echo "$W" > "$CKA_SESSION/c10-node"
for n in $(kubectl get nodes -o name); do kubectl uncordon "${n#node/}" >/dev/null 2>&1 || true; done
reset_ns c10
kubectl -n c10 apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: web}
spec:
  replicas: 4
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      containers: [{name: nginx, image: $IMG_NGINX}]
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata: {name: web-pdb}
spec:
  minAvailable: 3
  selector: {matchLabels: {app: web}}
---
apiVersion: v1
kind: Pod
metadata: {name: standalone}
spec:
  nodeName: $W
  containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "86400"]}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: cache}
spec:
  replicas: 1
  selector: {matchLabels: {app: cache}}
  template:
    metadata: {labels: {app: cache}}
    spec:
      nodeSelector: {kubernetes.io/hostname: $W}
      containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "86400"], volumeMounts: [{name: tmp, mountPath: /tmp/cache}]}]
      volumes: [{name: tmp, emptyDir: {}}]
YAML
wait_deploy c10 web; wait_deploy c10 cache
kubectl -n c10 wait --for=condition=Ready pod/standalone --timeout=60s >/dev/null
kubectl -n c10 get pods --field-selector spec.nodeName="$W" -l app=web -o name > "$CKA_SESSION/c10-before"
kubectl -n c10 get pods -l app=cache -o name >> "$CKA_SESSION/c10-before"
info "node to maintain: $W"
