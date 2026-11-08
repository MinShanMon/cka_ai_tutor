#!/usr/bin/env bash
# Helper (used by setup on re-run and by reset): join <node> back into the cluster with a fresh token.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
N="$1"; CP=$(control_plane_node)
if kubectl get node "$N" >/dev/null 2>&1 && node_ready "$N"; then exit 0; fi
info "re-joining $N"
JOIN=$(nexec "$CP" 'kubeadm token create --ttl 30m --print-join-command' | tail -1)
nexec "$N" "kubeadm reset -f >/dev/null 2>&1 || true; rm -rf /etc/cni/net.d/*; $JOIN"
wait_for 180 node_ready "$N" || warn "$N not Ready yet"
