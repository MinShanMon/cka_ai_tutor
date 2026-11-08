#!/usr/bin/env bash
# Three Deployments stuck in Pending for three different reasons.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
"$CKA_ROOT/scripts/components/local-path.sh" >/dev/null
reset_ns t01
for n in $(kubectl get nodes -l disktype -o name); do kubectl label "$n" disktype- >/dev/null; done
kubectl -n t01 apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: api}
spec:
  replicas: 1
  selector: {matchLabels: {app: api}}
  template:
    metadata: {labels: {app: api}}
    spec:
      containers:
      - name: api
        image: $IMG_NGINX
        resources:
          requests: {cpu: "100", memory: 64Mi}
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
      nodeSelector: {disktype: ssd}
      containers:
      - {name: web, image: $IMG_HTTPD}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: cache-data}
spec:
  storageClassName: fast-ssd
  accessModes: [ReadWriteOnce]
  resources: {requests: {storage: 1Gi}}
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
      - name: redis
        image: $IMG_REDIS
        volumeMounts: [{name: data, mountPath: /data}]
      volumes:
      - name: data
        persistentVolumeClaim: {claimName: cache-data}
YAML
info "3 deployments created in namespace t01"
