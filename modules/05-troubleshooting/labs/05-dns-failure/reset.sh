#!/usr/bin/env bash
# Restore the original Corefile and kube-dns Service ports.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl -n kube-system get cm cka-tutor-dns-backup >/dev/null 2>&1 || die "no backup found (kube-system/cka-tutor-dns-backup)"
kubectl -n kube-system create cm coredns --from-literal=Corefile="$(kj -n kube-system cm cka-tutor-dns-backup '{.data.Corefile}')" \
  --dry-run=client -o yaml | kubectl -n kube-system apply -f - >/dev/null 2>&1
kubectl -n kube-system patch svc kube-dns --type=json \
  -p="[{\"op\":\"replace\",\"path\":\"/spec/ports\",\"value\":$(kj -n kube-system cm cka-tutor-dns-backup '{.data.ports}')}]" >/dev/null
kubectl -n kube-system rollout restart deploy coredns >/dev/null
wait_deploy kube-system coredns 120
kubectl delete ns t05 --ignore-not-found --wait=false >/dev/null
info "cluster DNS restored"
