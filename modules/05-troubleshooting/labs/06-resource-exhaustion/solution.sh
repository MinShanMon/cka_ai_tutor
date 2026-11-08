#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: LimitRange
metadata: {name: defaults, namespace: t06}
spec:
  limits:
  - type: Container
    defaultRequest: {cpu: 100m, memory: 64Mi}
    default: {memory: 128Mi}
YAML
kubectl -n t06 set resources deploy batch --requests=cpu=150m,memory=64Mi >/dev/null
kubectl -n t06 rollout restart deploy report >/dev/null
echo requests.cpu > "$CKA_ANS/t06-quota.txt"
wait_deploy t06 batch 120; wait_deploy t06 report 120
