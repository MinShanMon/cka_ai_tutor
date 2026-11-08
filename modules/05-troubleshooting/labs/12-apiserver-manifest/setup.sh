#!/usr/bin/env bash
# DESTRUCTIVE: breaks /etc/kubernetes/manifests/kube-apiserver.yaml (two faults). kubectl will stop working.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(control_plane_node); [ -n "$CP" ] || die "no control plane node found"
echo "$CP" > "$CKA_SESSION/t12-node"
fresh=0; api_up && fresh=1
nexec "$CP" - <<SH
set -e
B=$BACKUP_DIR/t12; M=/etc/kubernetes/manifests/kube-apiserver.yaml; mkdir -p \$B
if [ "$fresh" = 1 ] || [ ! -f \$B/kube-apiserver.yaml ]; then cp \$M \$B/kube-apiserver.yaml; fi
sed -i -e 's#--authorization-mode=#--authorization-modes=#' -e 's#--etcd-servers=https://127.0.0.1:2379#--etcd-servers=https://127.0.0.1:2399#' \$M
SH
info "waiting for the API server to go down (up to 90s)"
wait_for 90 sh -c '! kubectl get --raw=/readyz --request-timeout=3s' || warn "API still answering; it will go down shortly"
info "kube-apiserver is broken on $CP. If you get stuck: reset-lab.sh 05 12"
