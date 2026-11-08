#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(cat "$CKA_SESSION/t11-node" 2>/dev/null || first_worker)
check_retry "node $W Ready" 60 node_ready "$W"
check_eq "kubelet active" "$(nexec "$W" 'systemctl is-active kubelet' 2>/dev/null)" "active"
check_eq "clientCAFile is /etc/kubernetes/pki/ca.crt" "$(nexec "$W" "awk '/clientCAFile:/{print \$2}' /var/lib/kubelet/config.yaml" 2>/dev/null)" "/etc/kubernetes/pki/ca.crt"
dropin_ok() { nexec "$W" 'systemctl cat kubelet' 2>/dev/null | grep -q -- '--kubeconfig=/etc/kubernetes/kubelet.conf'; }
check "drop-in --kubeconfig points to /etc/kubernetes/kubelet.conf" dropin_ok
stable() {
  local a b; a=$(nexec "$W" 'systemctl show kubelet -p NRestarts --value' 2>/dev/null); sleep 12
  b=$(nexec "$W" 'systemctl show kubelet -p NRestarts --value' 2>/dev/null)
  [ -n "$a" ] && [ "$a" = "$b" ] && [ "$(nexec "$W" 'systemctl is-active kubelet' 2>/dev/null)" = active ]
}
check "kubelet stays up (no restarts in 12s)" stable
verify_done
