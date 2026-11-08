#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(cat "$CKA_SESSION/t13-node" 2>/dev/null || control_plane_node)
nexec "$CP" "cp $BACKUP_DIR/t13/kube-scheduler.yaml $BACKUP_DIR/t13/kube-controller-manager.yaml /etc/kubernetes/manifests/"
for c in kube-scheduler kube-controller-manager; do
  wait_for 180 sh -c "[ \"\$(kubectl -n kube-system get pod $c-$CP -o jsonpath='{.status.conditions[?(@.type==\"Ready\")].status}')\" = True ]" || warn "$c not Ready yet"
done
kubectl delete ns t13 --ignore-not-found --wait=false >/dev/null
info "scheduler and controller-manager restored"
