#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
i=0
for name in $(kj -n kube-system svc kube-dns '{.spec.ports[*].name}'); do
  case "$name" in dns|dns-tcp) kubectl -n kube-system patch svc kube-dns --type=json -p="[{\"op\":\"replace\",\"path\":\"/spec/ports/$i/targetPort\",\"value\":53}]" >/dev/null;; esac
  i=$((i+1))
done
cf=$(kj -n kube-system cm coredns '{.data.Corefile}' | sed 's/\.lokal/.local/')
kubectl -n kube-system create cm coredns --from-literal=Corefile="$cf" --dry-run=client -o yaml | kubectl -n kube-system apply -f - >/dev/null 2>&1
kubectl -n kube-system rollout restart deploy coredns >/dev/null
kubectl -n t05 patch deploy app --type=json -p='[{"op":"replace","path":"/spec/template/spec/dnsPolicy","value":"ClusterFirst"},{"op":"remove","path":"/spec/template/spec/dnsConfig"}]' >/dev/null
wait_deploy kube-system coredns 120; wait_deploy t05 app 90
