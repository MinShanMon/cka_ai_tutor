#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl -n kube-system patch deploy metrics-server --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' >/dev/null
wait_deploy kube-system metrics-server 150
wait_for 120 sh -c 'kubectl top pods -n t07 --no-headers | grep -q burner && kubectl top pod duo -n t07 --containers --no-headers | grep -q hog'
sleep 20
kubectl top pods -n t07 --sort-by=cpu --no-headers | head -1 | awk '{print $1}' > "$CKA_ANS/t07-top-pod.txt"
kubectl top pod duo -n t07 --containers --no-headers | sort -k4 -h | tail -1 | awk '{print $2}' > "$CKA_ANS/t07-container.txt"
kubectl top nodes --sort-by=cpu > "$CKA_ANS/t07-nodes.txt"
