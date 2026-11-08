#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns c02 c02-apps
kubectl delete clusterrole node-viewer --ignore-not-found >/dev/null
kubectl delete clusterrolebinding monitor-node-viewer --ignore-not-found >/dev/null
rm -f "${CKA_ANS:?}"/c02-*
kubectl -n c02 create deploy monitor --image="$IMG_BUSYBOX" -- sleep 86400 >/dev/null
kubectl -n c02-apps create deploy app --image="$IMG_NGINX" >/dev/null
info "namespaces c02 and c02-apps ready"
