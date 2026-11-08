#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
V=$(sed -n 1p "$CKA_SESSION/c11"); CP=$(sed -n 3p "$CKA_SESSION/c11"); W=$(sed -n 4p "$CKA_SESSION/c11")
[ "$V" = none ] && { info "nothing to upgrade"; exit 0; }
M="${V%.*}"
pkgs() { # node mode
  nexec "$1" "set -e; export DEBIAN_FRONTEND=noninteractive
sed -i 's#/v1\.[0-9]*/#/v$M/#' /etc/apt/sources.list.d/kubernetes.list
apt-get update -qq
apt-mark unhold kubeadm >/dev/null && apt-get install -y -qq kubeadm='$V-*' >/dev/null && apt-mark hold kubeadm >/dev/null
if [ $2 = cp ]; then kubeadm upgrade apply -y v$V >/dev/null; else kubeadm upgrade node >/dev/null; fi"
}
kubelet_up() {
  kubectl drain "$1" --ignore-daemonsets --delete-emptydir-data --force --timeout=180s >/dev/null 2>&1 || true
  nexec "$1" "set -e; export DEBIAN_FRONTEND=noninteractive
apt-mark unhold kubelet kubectl >/dev/null && apt-get install -y -qq kubelet='$V-*' kubectl='$V-*' >/dev/null && apt-mark hold kubelet kubectl >/dev/null
systemctl daemon-reload && systemctl restart kubelet"
  wait_for 180 node_ready "$1"; kubectl uncordon "$1" >/dev/null
}
pkgs "$CP" cp; wait_for 180 api_up; kubelet_up "$CP"
[ -n "$W" ] && { pkgs "$W" node; kubelet_up "$W"; }
