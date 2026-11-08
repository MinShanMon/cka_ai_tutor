#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
"$CKA_ROOT/scripts/components/local-path.sh" >/dev/null
reset_ns s03
kubectl delete sc growable --ignore-not-found >/dev/null
kubectl apply -f - >/dev/null <<YAML
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: {name: growable}
provisioner: rancher.io/local-path
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: grow, namespace: s03}
spec: {storageClassName: growable, accessModes: [ReadWriteOnce], resources: {requests: {storage: 100Mi}}}
---
apiVersion: v1
kind: Pod
metadata: {name: grow-user, namespace: s03}
spec:
  containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "3600"], volumeMounts: [{name: d, mountPath: /data}]}]
  volumes: [{name: d, persistentVolumeClaim: {claimName: grow}}]
---
apiVersion: v1
kind: ConfigMap
metadata: {name: cfg, namespace: s03}
data: {app.conf: "mode=prod"}
---
apiVersion: v1
kind: Secret
metadata: {name: sec, namespace: s03}
stringData: {token: "abc123"}
YAML
kubectl -n s03 wait --for=condition=Ready pod/grow-user --timeout=120s >/dev/null
info "namespace s03 ready (PVC grow 100Mi on StorageClass growable)"
