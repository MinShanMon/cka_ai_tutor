#!/usr/bin/env bash
# Copy the cluster's admin kubeconfig to ~/.kube/cka-lab so kubectl works from the Mac.
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/common.sh"
need_tool
mkdir -p "$HOME/.kube"
vm_sh "$CP_NAME" 'cat /etc/kubernetes/admin.conf' > "$KCFG.tmp"
ip=$(vm_ip "$CP_NAME")
sed -E "s#server: https://[^:]+:6443#server: https://$ip:6443#" "$KCFG.tmp" > "$KCFG" && rm -f "$KCFG.tmp"
chmod 600 "$KCFG"
KUBECONFIG="$KCFG" kubectl config rename-context "$(KUBECONFIG="$KCFG" kubectl config current-context)" cka-lab >/dev/null 2>&1 || true
info "kubeconfig written: $KCFG (context cka-lab, server https://$ip:6443)"
echo "    export KUBECONFIG=$KCFG"
