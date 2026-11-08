#!/usr/bin/env bash
# DESTRUCTIVE: you will restore etcd from a snapshot. Original etcd manifest saved for reset.sh.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(control_plane_node); [ -n "$CP" ] || die "no control plane node"
echo "$CP" > "$CKA_SESSION/c09-node"
"$CKA_ROOT/scripts/components/node-tools.sh" "$CP" >/dev/null
api_up || die "API server is down; fix the cluster first"
nexec "$CP" "grep -q 'path: /var/lib/etcd\$' /etc/kubernetes/manifests/etcd.yaml" || \
  die "etcd on $CP does not use /var/lib/etcd (an earlier restore is active). Run: reset-lab.sh 01 09"
nexec "$CP" "mkdir -p $BACKUP_DIR/c09 && cp /etc/kubernetes/manifests/etcd.yaml $BACKUP_DIR/c09/etcd.yaml && rm -rf /var/lib/etcd-restore /root/cka-backup && mkdir -p /root/cka-backup"
reset_ns c09
kubectl -n c09 create cm keep-me --from-literal=state=before-backup >/dev/null
info "ready. Control plane: $CP. ConfigMap c09/keep-me exists."
