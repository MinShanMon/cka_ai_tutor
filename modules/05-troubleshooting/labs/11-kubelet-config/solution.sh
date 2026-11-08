#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(cat "$CKA_SESSION/t11-node" 2>/dev/null || first_worker)
nexec "$W" - <<'SH'
set -e
sed -i 's#^\(\s*clientCAFile:\).*#\1 /etc/kubernetes/pki/ca.crt#' /var/lib/kubelet/config.yaml
for f in $(systemctl show kubelet -p DropInPaths --value); do sed -i 's#--kubeconfig=/etc/kubernetes/kubelet-conf.yaml#--kubeconfig=/etc/kubernetes/kubelet.conf#' "$f"; done
systemctl daemon-reload; systemctl restart kubelet
SH
wait_for 120 node_ready "$W"
