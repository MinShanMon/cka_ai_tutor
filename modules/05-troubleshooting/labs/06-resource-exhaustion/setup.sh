#!/usr/bin/env bash
# A namespace quota that blocks two Deployments in two different ways.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns t06
rm -f "$CKA_ANS/t06-quota.txt"
kubectl -n t06 apply -f - >/dev/null <<YAML
apiVersion: v1
kind: ResourceQuota
metadata: {name: compute}
spec:
  hard: {pods: "10", requests.cpu: "1", requests.memory: 1Gi, limits.memory: 2Gi}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: batch}
spec:
  replicas: 5
  selector: {matchLabels: {app: batch}}
  template:
    metadata: {labels: {app: batch}}
    spec:
      containers:
      - name: batch
        image: $IMG_BUSYBOX
        command: [sleep, "86400"]
        resources:
          requests: {cpu: 300m, memory: 64Mi}
          limits: {memory: 128Mi}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: report}
spec:
  replicas: 1
  selector: {matchLabels: {app: report}}
  template:
    metadata: {labels: {app: report}}
    spec:
      containers:
      - {name: report, image: $IMG_BUSYBOX, command: [sleep, "86400"]}
YAML
info "namespace t06 ready"
