#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns n02
rm -f "${CKA_ANS:?}"/n02-*
kubectl -n n02 apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: StatefulSet
metadata: {name: db}
spec:
  serviceName: db
  replicas: 3
  selector: {matchLabels: {app: db}}
  template:
    metadata: {labels: {app: db}}
    spec:
      containers: [{name: db, image: $IMG_NGINX, ports: [{containerPort: 80}]}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: web-a}
spec:
  replicas: 2
  selector: {matchLabels: {app: web, track: a}}
  template:
    metadata: {labels: {app: web, track: a}}
    spec:
      containers: [{name: web, image: $IMG_NGINX, readinessProbe: {httpGet: {path: /, port: 80}, periodSeconds: 3}}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: web-b}
spec:
  replicas: 1
  selector: {matchLabels: {app: web, track: b}}
  template:
    metadata: {labels: {app: web, track: b}}
    spec:
      containers: [{name: web, image: $IMG_NGINX, readinessProbe: {httpGet: {path: /healthz, port: 80}, periodSeconds: 3}}]
---
apiVersion: v1
kind: Service
metadata: {name: web}
spec:
  selector: {app: web}
  ports: [{port: 80}]
---
apiVersion: v1
kind: Pod
metadata: {name: legacy-backend, labels: {role: legacy-backend}}
spec:
  containers: [{name: c, image: $IMG_HTTPD}]
YAML
ensure_client n02
wait_deploy n02 web-a; kubectl -n n02 wait --for=condition=Ready pod/legacy-backend --timeout=90s >/dev/null
info "namespace n02 ready"
