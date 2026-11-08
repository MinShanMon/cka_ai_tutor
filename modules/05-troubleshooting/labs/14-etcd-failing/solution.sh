#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(cat "$CKA_SESSION/t14-node" 2>/dev/null || control_plane_node)
nexec "$CP" "sed -i -e 's#--cert-file=/etc/kubernetes/pki/etcd/server.cert#--cert-file=/etc/kubernetes/pki/etcd/server.crt#' -e '/--listen-client-urls=/ s#:2377#:2379#g' /etc/kubernetes/manifests/etcd.yaml"
wait_for 300 api_up
