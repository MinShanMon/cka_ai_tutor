#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(cat "$CKA_SESSION/t10-node" 2>/dev/null || first_worker)
nexec "$W" 'systemctl enable --now containerd && systemctl enable --now kubelet'
wait_for 120 node_ready "$W" && info "$W Ready" || warn "$W not Ready yet"
kubectl delete ns t10 --ignore-not-found --wait=false >/dev/null
