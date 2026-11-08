#!/usr/bin/env bash
# DESTRUCTIVE: removes a worker from the cluster (drain, kubeadm reset, delete node).
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
HERE="$(cd "$(dirname "$0")" && pwd)"
N=$(cat "$CKA_SESSION/c08-node" 2>/dev/null || true)
[ -n "$N" ] || N=$(second_worker); [ -n "$N" ] || N=$(first_worker)
[ -n "$N" ] || die "this lab needs a worker node"
echo "$N" > "$CKA_SESSION/c08-node"
"$HERE/rejoin.sh" "$N"            # re-run safety: make sure it's in the cluster first
rm -f "${CKA_ANS:?}"/c08-*
CP=$(control_plane_node)
nexec "$CP" "kubeadm token list 2>/dev/null | awk '/cka-lab/{print \$1}' | while read -r t; do kubeadm token delete \$t >/dev/null; done; true"
info "removing $N from the cluster"
kubectl drain "$N" --ignore-daemonsets --delete-emptydir-data --force --timeout=120s >/dev/null 2>&1 || warn "drain incomplete"
nexec "$N" 'kubeadm reset -f >/dev/null 2>&1; rm -rf /etc/cni/net.d/* /root/.kube; iptables -F; iptables -t nat -F; iptables -t mangle -F; iptables -X; true'
kubectl delete node "$N" >/dev/null
info "node $N is reset and no longer in the cluster. Stuck? reset-lab.sh 01 08"
