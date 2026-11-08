#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl -n w07 create quota team-quota --hard=requests.cpu=2,requests.memory=2Gi,limits.cpu=4,limits.memory=4Gi,pods=10 >/dev/null
kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: LimitRange
metadata: {name: container-limits, namespace: w07}
spec:
  limits:
  - type: Container
    default: {cpu: 500m, memory: 256Mi}
    defaultRequest: {cpu: 100m, memory: 128Mi}
    max: {cpu: "1", memory: 1Gi}
---
apiVersion: v1
kind: Pod
metadata: {name: guaranteed, namespace: w07}
spec:
  containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "3600"], resources: {requests: {cpu: 100m, memory: 64Mi}, limits: {cpu: 100m, memory: 64Mi}}}]
YAML
kubectl -n w07 create deploy app --image="$IMG_NGINX" --replicas=2 >/dev/null
kubectl -n w07 set resources deploy app --requests=cpu=200m,memory=128Mi --limits=cpu=400m,memory=256Mi >/dev/null
kubectl -n w07 run defaults --image="$IMG_BUSYBOX" -- sleep 3600 >/dev/null
err=$(kubectl -n w07 run huge --image="$IMG_BUSYBOX" --overrides='{"spec":{"containers":[{"name":"huge","image":"'"$IMG_BUSYBOX"'","command":["sleep","3600"],"resources":{"requests":{"cpu":"2"},"limits":{"cpu":"2"}}}]}}' 2>&1 || true)
echo LimitRange > "$CKA_ANS/w07-rejected-by.txt"
wait_deploy w07 app
wait_for 60 sh -c "kubectl -n w07 get quota team-quota -o jsonpath='{.status.used.requests\.cpu}' | grep -q 600m"
kj -n w07 quota team-quota '{.status.used.requests\.cpu}' > "$CKA_ANS/w07-used-cpu.txt"
