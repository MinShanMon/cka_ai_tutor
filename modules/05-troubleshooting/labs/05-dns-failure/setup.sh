#!/usr/bin/env bash
# DESTRUCTIVE (cluster DNS): breaks the Corefile and the kube-dns Service, plus one pod's dnsPolicy.
# Originals are saved once in kube-system/cm cka-tutor-dns-backup. reset.sh restores them.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns t05
# refresh the backup only while DNS is healthy (so a re-run never backs up the broken state)
healthy=1
kj -n kube-system cm coredns '{.data.Corefile}' | grep -q '\.lokal' && healthy=0
kj -n kube-system svc kube-dns '{.spec.ports[*].targetPort}' | grep -q 5353 && healthy=0
if [ "$healthy" = 1 ] || ! kubectl -n kube-system get cm cka-tutor-dns-backup >/dev/null 2>&1; then
  kubectl -n kube-system delete cm cka-tutor-dns-backup --ignore-not-found >/dev/null
  kubectl -n kube-system create cm cka-tutor-dns-backup \
    --from-literal=Corefile="$(kj -n kube-system cm coredns '{.data.Corefile}')" \
    --from-literal=ports="$(kubectl -n kube-system get svc kube-dns -o jsonpath='{.spec.ports}')" >/dev/null
fi
# 1) Corefile: cluster zone typo
orig=$(kubectl -n kube-system get cm cka-tutor-dns-backup -o jsonpath='{.data.Corefile}')
broken=$(printf '%s\n' "$orig" | sed -E 's/^([[:space:]]*kubernetes[[:space:]]+)([a-z0-9.-]+)\.local([[:space:]])/\1\2.lokal\3/')
kubectl -n kube-system create cm coredns --from-literal=Corefile="$broken" --dry-run=client -o yaml | kubectl -n kube-system apply -f - >/dev/null 2>&1
# 2) kube-dns Service: dns ports point to the wrong targetPort
i=0
for name in $(kj -n kube-system svc kube-dns '{.spec.ports[*].name}'); do
  case "$name" in dns|dns-tcp)
    kubectl -n kube-system patch svc kube-dns --type=json -p="[{\"op\":\"replace\",\"path\":\"/spec/ports/$i/targetPort\",\"value\":5353}]" >/dev/null ;;
  esac
  i=$((i+1))
done
kubectl -n kube-system rollout restart deploy coredns >/dev/null
# 3) app pod with a custom DNS config
kubectl -n t05 apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: backend}
spec:
  replicas: 1
  selector: {matchLabels: {app: backend}}
  template:
    metadata: {labels: {app: backend}}
    spec:
      containers: [{name: nginx, image: $IMG_NGINX, ports: [{containerPort: 80}]}]
---
apiVersion: v1
kind: Service
metadata: {name: backend}
spec:
  selector: {app: backend}
  ports: [{port: 80}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: app}
spec:
  replicas: 1
  selector: {matchLabels: {app: app}}
  template:
    metadata: {labels: {app: app}}
    spec:
      dnsPolicy: None
      dnsConfig:
        nameservers: [9.9.9.9]
        searches: [example.com]
      containers: [{name: app, image: $IMG_BUSYBOX, command: [sleep, "86400"]}]
YAML
ensure_client t05
wait_deploy t05 backend; wait_deploy t05 app
wait_deploy kube-system coredns 120 || true
info "DNS is now broken. If you get stuck: reset-lab.sh 05 05"
