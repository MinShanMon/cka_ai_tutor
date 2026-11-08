#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(cat "$CKA_SESSION/t14-node" 2>/dev/null || control_plane_node)
nexec "$CP" "cp $BACKUP_DIR/t14/etcd.yaml /etc/kubernetes/manifests/etcd.yaml"
info "waiting for etcd + API server (up to 4 min)"
wait_for 240 api_up && info "API server back" || warn "not back yet: check crictl ps -a on $CP"
