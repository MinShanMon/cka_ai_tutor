#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(cat "$CKA_SESSION/t12-node" 2>/dev/null || control_plane_node)
M=$(nexec "$CP" 'cat /etc/kubernetes/manifests/kube-apiserver.yaml' 2>/dev/null)
mhas() { echo "$M" | grep -q -- "$1"; }
mnot() { ! echo "$M" | grep -q -- "$1"; }
check "manifest uses --authorization-mode= (valid flag)" mhas '--authorization-mode='
check "no invalid --authorization-modes flag" mnot '--authorization-modes='
check "manifest --etcd-servers on port 2379" mhas '--etcd-servers=https://127.0.0.1:2379'
check_eq "exactly one apiserver manifest in /etc/kubernetes/manifests" "$(nexec "$CP" 'ls /etc/kubernetes/manifests | grep -c apiserver' 2>/dev/null)" "1"
check_retry "API server /readyz ok" 120 api_up
check "kubectl get nodes works" kubectl get nodes
check_retry "kube-apiserver mirror pod Ready" 60 sh -c "[ \"\$(kubectl -n kube-system get pod kube-apiserver-$CP -o jsonpath='{.status.conditions[?(@.type==\"Ready\")].status}')\" = True ]"
verify_done
