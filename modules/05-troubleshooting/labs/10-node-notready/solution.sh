#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(cat "$CKA_SESSION/t10-node" 2>/dev/null || first_worker)
nexec "$W" 'systemctl enable --now containerd && systemctl enable --now kubelet' >/dev/null 2>&1
wait_for 120 node_ready "$W"
kubectl -n t10 wait --for=condition=Ready pod/pinned --timeout=120s >/dev/null
