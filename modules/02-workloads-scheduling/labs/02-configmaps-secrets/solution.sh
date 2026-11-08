#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl -n w02 create cm app-config --from-literal=APP_MODE=prod --from-literal=APP_PORT=8080 --from-file="$CKA_WORK/w02/settings.ini" >/dev/null
kubectl -n w02 create secret generic db-creds --from-literal=username=admin --from-literal='password=S3cr3t!' >/dev/null
printf 'apiVersion: v1\nkind: ConfigMap\nmetadata: {name: release, namespace: w02}\nimmutable: true\ndata: {version: "1.0"}\n' | kubectl apply -f - >/dev/null
kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata: {name: app, namespace: w02}
spec:
  containers:
  - name: app
    image: $IMG_BUSYBOX
    command: [sleep, "3600"]
    env: [{name: MODE, valueFrom: {configMapKeyRef: {name: app-config, key: APP_MODE}}}]
    envFrom: [{secretRef: {name: db-creds}}]
    volumeMounts:
    - {name: cfg, mountPath: /etc/app}
    - {name: creds, mountPath: /etc/creds, readOnly: true}
  volumes:
  - {name: cfg, configMap: {name: app-config, items: [{key: settings.ini, path: settings.ini}]}}
  - {name: creds, secret: {secretName: db-creds}}
YAML
kubectl -n w02 wait --for=condition=Ready pod/app --timeout=90s >/dev/null
