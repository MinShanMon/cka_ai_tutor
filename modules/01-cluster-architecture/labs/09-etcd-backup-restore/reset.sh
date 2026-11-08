#!/usr/bin/env bash
# Put the original etcd manifest (data dir /var/lib/etcd) back.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(cat "$CKA_SESSION/c09-node" 2>/dev/null || control_plane_node)
nexec "$CP" "test -f $BACKUP_DIR/c09/etcd.yaml && cp $BACKUP_DIR/c09/etcd.yaml /etc/kubernetes/manifests/etcd.yaml"
info "waiting for etcd + API server (up to 4 min)"
if wait_for 240 api_up; then
  nexec "$CP" 'sleep 20; grep -q "path: /var/lib/etcd-restore" /etc/kubernetes/manifests/etcd.yaml || rm -rf /var/lib/etcd-restore'
  info "etcd back on /var/lib/etcd"
else warn "API not back yet; check crictl ps -a on $CP"; fi
