#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns w03
kubectl -n w03 apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: web}
spec:
  replicas: 2
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      containers: [{name: nginx, image: $IMG_NGINX, ports: [{containerPort: 80}]}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: slow}
spec:
  replicas: 1
  selector: {matchLabels: {app: slow}}
  template:
    metadata: {labels: {app: slow}}
    spec:
      containers:
      - name: slow
        image: $IMG_BUSYBOX
        command: ["sh","-c","echo warming up; sleep 25; mkdir -p /www; echo ok > /www/index.html; exec httpd -f -p 8080 -h /www"]
        livenessProbe: {tcpSocket: {port: 8080}, periodSeconds: 5, failureThreshold: 2}
YAML
info "namespace w03 ready (slow will start crash-looping in ~10s)"
