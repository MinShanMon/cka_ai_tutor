#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
"$CKA_ROOT/scripts/components/traefik.sh"
reset_ns n07 n07-team
rm -f "${CKA_ANS:?}"/n07-*
kubectl -n n07 create deploy app --image="$IMG_WHOAMI" >/dev/null; kubectl -n n07 expose deploy app --port=80 >/dev/null
kubectl -n n07-team create deploy store --image="$IMG_WHOAMI" >/dev/null; kubectl -n n07-team expose deploy store --port=80 >/dev/null
kubectl label ns n07-team gateway-access=yes --overwrite >/dev/null
ensure_client n07
wait_deploy n07 app; wait_deploy n07-team store
info "ready: GatewayClass traefik, namespaces n07 + n07-team"
