#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(first_worker); [ -n "$W" ] || W=$(control_plane_node)
echo "$W" > "$CKA_SESSION/w06-node"
rm -f "${CKA_ANS:?}"/w06-*
nexec "$W" 'p=$(awk "/staticPodPath:/{print \$2}" /var/lib/kubelet/config.yaml); rm -f "$p/static-web.yaml" "$p/static-busybox.yaml"; true'
kubectl delete pod -A -l cka-tutor=w06 --ignore-not-found >/dev/null 2>&1 || true
info "node for this lab: $W"
