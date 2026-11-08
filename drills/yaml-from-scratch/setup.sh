#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../.." && pwd)/scripts/lib.sh"
reset_ns yaml
kubectl delete pv pv-y --ignore-not-found --wait=false >/dev/null
kubectl -n yaml create deploy web --image="$IMG_NGINX" >/dev/null
kubectl -n yaml expose deploy web --port=80 >/dev/null
date +%s > "$CKA_SESSION/yaml-start"
info "namespace yaml ready. Clock is running."
