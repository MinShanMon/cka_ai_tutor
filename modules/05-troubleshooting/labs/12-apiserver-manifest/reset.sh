#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(cat "$CKA_SESSION/t12-node" 2>/dev/null || control_plane_node)
nexec "$CP" "cp $BACKUP_DIR/t12/kube-apiserver.yaml /etc/kubernetes/manifests/kube-apiserver.yaml"
info "waiting for the API server (up to 3 min)"
wait_for 180 api_up && info "API server back" || warn "API server not back yet: check crictl ps on $CP"
