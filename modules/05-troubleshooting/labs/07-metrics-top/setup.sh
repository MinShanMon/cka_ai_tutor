#!/usr/bin/env bash
# metrics-server installed but broken (kubelet TLS); workloads with different CPU/memory usage.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
"$CKA_ROOT/scripts/components/metrics-server.sh" >/dev/null
reset_ns t07
rm -f "${CKA_ANS:?}"/t07-*.txt
kubectl -n t07 apply -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata: {name: burner, labels: {app: load}}
spec:
  containers:
  - {name: burner, image: $IMG_BUSYBOX, command: ["sh","-c","while :; do :; done"], resources: {limits: {cpu: 400m, memory: 32Mi}}}
---
apiVersion: v1
kind: Pod
metadata: {name: warm, labels: {app: load}}
spec:
  containers:
  - {name: warm, image: $IMG_BUSYBOX, command: ["sh","-c","while :; do :; done"], resources: {limits: {cpu: 80m, memory: 32Mi}}}
---
apiVersion: v1
kind: Pod
metadata: {name: idle, labels: {app: load}}
spec:
  containers:
  - {name: idle, image: $IMG_BUSYBOX, command: [sleep, "86400"]}
---
apiVersion: v1
kind: Pod
metadata: {name: duo, labels: {app: load}}
spec:
  containers:
  - {name: light, image: $IMG_BUSYBOX, command: [sleep, "86400"]}
  - {name: hog, image: $IMG_BUSYBOX, command: ["sh","-c","x=\$(head -c 40000000 /dev/zero | tr '\\\\0' a); sleep 86400"], resources: {limits: {memory: 160Mi}}}
YAML
# break metrics-server: drop --kubelet-insecure-tls (replace the pod so no healthy old one survives)
args=$(kj -n kube-system deploy metrics-server '{.spec.template.spec.containers[0].args[*]}')
idx=0; for a in $args; do [ "$a" = "--kubelet-insecure-tls" ] && break; idx=$((idx+1)); done
kubectl -n kube-system scale deploy metrics-server --replicas=0 >/dev/null
if echo " $args " | grep -q ' --kubelet-insecure-tls '; then
  kubectl -n kube-system patch deploy metrics-server --type=json -p="[{\"op\":\"remove\",\"path\":\"/spec/template/spec/containers/0/args/$idx\"}]" >/dev/null
else  # cluster already uses signed kubelet certs: break it another way
  kubectl -n kube-system patch deploy metrics-server --type=json -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-port=10251"}]' >/dev/null
fi
kubectl -n kube-system scale deploy metrics-server --replicas=1 >/dev/null
kubectl -n t07 wait --for=condition=Ready pod --all --timeout=90s >/dev/null
info "namespace t07 ready"
