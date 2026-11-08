#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(cat "$CKA_SESSION/t12-node" 2>/dev/null || control_plane_node)
nexec "$CP" "sed -i -e 's#--authorization-modes=#--authorization-mode=#' -e 's#--etcd-servers=https://127.0.0.1:2399#--etcd-servers=https://127.0.0.1:2379#' /etc/kubernetes/manifests/kube-apiserver.yaml"
wait_for 240 api_up
