#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
"$CKA_ROOT/scripts/components/metrics-server.sh"
reset_ns w08
kubectl -n w08 apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: burner}
spec:
  replicas: 1
  selector: {matchLabels: {app: burner}}
  template:
    metadata: {labels: {app: burner}}
    spec:
      containers:
      - name: burner
        image: $IMG_BUSYBOX
        command: ["sh","-c","while :; do :; done"]
        resources: {requests: {cpu: 50m}, limits: {cpu: 100m}}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: web}
spec:
  replicas: 1
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      containers: [{name: nginx, image: $IMG_NGINX}]
---
apiVersion: v1
kind: Pod
metadata: {name: resizable}
spec:
  containers:
  - name: app
    image: $IMG_BUSYBOX
    command: [sleep, "86400"]
    resources: {requests: {cpu: 100m, memory: 64Mi}, limits: {cpu: 200m, memory: 128Mi}}
YAML
wait_deploy w08 burner; wait_deploy w08 web
kubectl -n w08 wait --for=condition=Ready pod/resizable --timeout=60s >/dev/null
info "namespace w08 ready (burner uses ~200% of its CPU request)"
