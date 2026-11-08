#!/usr/bin/env bash
# CoreDNS customisation lab. Restores the Corefile saved on first run, so re-runs start clean.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
B=cka-tutor-coredns-n03-backup
if kubectl -n kube-system get cm $B >/dev/null 2>&1; then
  kubectl -n kube-system create cm coredns --from-literal=Corefile="$(kj -n kube-system cm $B '{.data.Corefile}')" --dry-run=client -o yaml | kubectl -n kube-system apply -f - >/dev/null 2>&1
  kubectl -n kube-system rollout restart deploy coredns >/dev/null; wait_deploy kube-system coredns 120
else
  cf=$(kj -n kube-system cm coredns '{.data.Corefile}')
  echo "$cf" | grep -q 'lokal' && die "CoreDNS is broken (lab 05-05 left it). Run: reset-lab.sh 05 05"
  kubectl -n kube-system create cm $B --from-literal=Corefile="$cf" >/dev/null
fi
reset_ns n03
rm -f "${CKA_ANS:?}"/n03-*
kubectl -n n03 create deploy web --image="$IMG_NGINX" >/dev/null
kubectl -n n03 expose deploy web --port=80 >/dev/null
ensure_client n03
wait_deploy n03 web
info "namespace n03 ready"
