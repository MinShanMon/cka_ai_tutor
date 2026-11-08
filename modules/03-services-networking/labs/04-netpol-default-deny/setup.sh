#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
"$CKA_ROOT/scripts/components/netpol-check.sh"
reset_ns n04 n04-ext
kubectl -n n04 create deploy web --image="$IMG_NGINX" >/dev/null
kubectl -n n04 expose deploy web --port=80 >/dev/null
kubectl -n n04 create deploy api --image="$IMG_AGNHOST" -- /agnhost netexec --http-port=8080 >/dev/null
kubectl -n n04 expose deploy api --port=8080 >/dev/null
ensure_client n04 frontend role=frontend
ensure_client n04 other role=other
ensure_client n04-ext outsider role=frontend
wait_deploy n04 web; wait_deploy n04 api
info "namespaces n04 and n04-ext ready"
