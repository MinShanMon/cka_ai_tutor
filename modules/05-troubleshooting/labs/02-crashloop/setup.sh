#!/usr/bin/env bash
# Three Deployments that keep restarting for three different reasons.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns t02
kubectl -n t02 apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: web}
spec:
  replicas: 1
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      containers:
      - name: nginx
        image: $IMG_NGINX
        ports: [{containerPort: 80}]
        livenessProbe:
          httpGet: {path: /, port: 8080}
          initialDelaySeconds: 2
          periodSeconds: 3
          failureThreshold: 2
---
apiVersion: v1
kind: ConfigMap
metadata: {name: reader-config}
data:
  app.cfg: |
    mode=production
    workers=4
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: reader}
spec:
  replicas: 1
  selector: {matchLabels: {app: reader}}
  template:
    metadata: {labels: {app: reader}}
    spec:
      containers:
      - name: reader
        image: $IMG_BUSYBOX
        command: ["sh","-c","cat /config/app.conf && echo config-loaded && sleep 86400"]
        volumeMounts: [{name: cfg, mountPath: /config}]
      volumes:
      - name: cfg
        configMap: {name: reader-config}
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
      containers:
      - name: cache
        image: $IMG_BUSYBOX
        command: ["sh","-c","echo allocating; x=\$(head -c 30000000 /dev/zero | tr '\\\\0' a); echo allocated \${#x} bytes; sleep 86400"]
        resources:
          requests: {memory: 16Mi}
          limits: {memory: 20Mi}
YAML
info "3 deployments created in namespace t02 (they need ~30s to start failing)"
