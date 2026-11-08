#!/usr/bin/env bash
# DESTRUCTIVE: breaks the etcd static pod (wrong cert path + wrong client listen port).
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(control_plane_node); [ -n "$CP" ] || die "no control plane node found"
echo "$CP" > "$CKA_SESSION/t14-node"
"$CKA_ROOT/scripts/components/node-tools.sh" "$CP" >/dev/null
fresh=0; api_up && fresh=1
nexec "$CP" - <<SH
set -e
B=$BACKUP_DIR/t14; M=/etc/kubernetes/manifests/etcd.yaml; mkdir -p \$B
if [ "$fresh" = 1 ] || [ ! -f \$B/etcd.yaml ]; then cp \$M \$B/etcd.yaml; fi
sed -i -e 's#--cert-file=/etc/kubernetes/pki/etcd/server.crt#--cert-file=/etc/kubernetes/pki/etcd/server.cert#' \
       -e '/--listen-client-urls=/ s#:2379#:2377#g' \$M
SH
info "waiting for the API server to fail (up to 120s)"
wait_for 120 sh -c '! kubectl get --raw=/readyz --request-timeout=3s' || warn "API still answering; it will fail shortly"
info "etcd is broken on $CP. If you get stuck: reset-lab.sh 05 14"
