#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns s01
for pv in pv-data pv-shared pv-small; do
  kubectl patch pv $pv -p '{"metadata":{"finalizers":null}}' >/dev/null 2>&1 || true
  kubectl delete pv $pv --ignore-not-found --wait=false >/dev/null
done
rm -f "${CKA_ANS:?}"/s01-*
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: PersistentVolume
metadata: {name: pv-small}
spec:
  capacity: {storage: 600Mi}
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath: {path: /mnt/cka-s01/small, type: DirectoryOrCreate}
YAML
info "namespace s01 ready; PV pv-small (600Mi, RWO, manual) exists as a decoy"
