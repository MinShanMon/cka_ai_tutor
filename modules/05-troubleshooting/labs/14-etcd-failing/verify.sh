#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(cat "$CKA_SESSION/t14-node" 2>/dev/null || control_plane_node)
M=$(nexec "$CP" 'cat /etc/kubernetes/manifests/etcd.yaml' 2>/dev/null)
mhas() { echo "$M" | grep -q -- "$1"; }
mnot() { ! echo "$M" | grep -q -- "$1"; }
check "etcd --cert-file is server.crt" mhas '--cert-file=/etc/kubernetes/pki/etcd/server.crt'
check "etcd listens for clients on 2379 (no :2377)" sh -c "echo \"\$0\" | grep -- '--listen-client-urls=' | grep -q ':2379' && ! echo \"\$0\" | grep -q ':2377'" "$M"
check "etcdctl endpoint health" nexec "$CP" 'ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key endpoint health'
check_retry "API server /readyz ok" 120 api_up
check "kubectl get nodes works" kubectl get nodes
check_eq "exactly one etcd manifest" "$(nexec "$CP" 'ls /etc/kubernetes/manifests | grep -c etcd' 2>/dev/null)" "1"
verify_done
