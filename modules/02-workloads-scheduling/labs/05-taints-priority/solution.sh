#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(cat "$CKA_SESSION/w05-node")
kubectl taint node "$W" dedicated=gpu:NoSchedule --overwrite >/dev/null
kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata: {name: gpu-job, namespace: w05}
spec:
  nodeSelector: {kubernetes.io/hostname: $W}
  tolerations: [{key: dedicated, operator: Equal, value: gpu, effect: NoSchedule}]
  containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "3600"]}]
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: high-priority}
value: 1000000
globalDefault: false
description: business critical
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: low-priority}
value: 1000
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: critical, namespace: w05}
spec:
  replicas: 2
  selector: {matchLabels: {app: critical}}
  template:
    metadata: {labels: {app: critical}}
    spec:
      priorityClassName: high-priority
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      containers: [{name: nginx, image: $IMG_NGINX}]
YAML
kubectl -n w05 wait --for=condition=Ready pod/gpu-job --timeout=90s >/dev/null
kubectl taint node "$W" dedicated- >/dev/null
echo NoExecute > "$CKA_ANS/w05-effect.txt"
wait_deploy w05 critical
