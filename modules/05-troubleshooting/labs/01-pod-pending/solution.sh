#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl -n t01 set resources deploy api --requests=cpu=100m,memory=64Mi >/dev/null
W=$(first_worker); kubectl label node "${W:-$(control_plane_node)}" disktype=ssd --overwrite >/dev/null
kubectl -n t01 delete pvc cache-data --wait=false >/dev/null
wait_for 60 sh -c '! kubectl -n t01 get pvc cache-data >/dev/null 2>&1'
kubectl -n t01 apply -f - >/dev/null <<YAML
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: cache-data}
spec:
  storageClassName: local-path
  accessModes: [ReadWriteOnce]
  resources: {requests: {storage: 1Gi}}
YAML
for d in api web cache; do wait_deploy t01 $d 150; done
