#!/usr/bin/env bash
# Image pull failures: a tag typo, a bad registry host, a broken init container image.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns t03
kubectl -n t03 apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: frontend}
spec:
  replicas: 2
  selector: {matchLabels: {app: frontend}}
  template:
    metadata: {labels: {app: frontend}}
    spec:
      containers:
      - {name: nginx, image: "nginx:1.30-alpnie"}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: backend}
spec:
  replicas: 1
  selector: {matchLabels: {app: backend}}
  template:
    metadata: {labels: {app: backend}}
    spec:
      containers:
      - {name: httpd, image: "docker.i0/library/httpd:2.4-alpine"}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: worker}
spec:
  replicas: 1
  selector: {matchLabels: {app: worker}}
  template:
    metadata: {labels: {app: worker}}
    spec:
      initContainers:
      - {name: wait, image: "busybox:1.37.9", command: ["sh","-c","echo init done"]}
      containers:
      - {name: worker, image: "$IMG_BUSYBOX", command: ["sleep","86400"]}
YAML
info "3 deployments created in namespace t03"
