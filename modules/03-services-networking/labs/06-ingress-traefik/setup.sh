#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
need openssl
"$CKA_ROOT/scripts/components/traefik.sh"
reset_ns n06
rm -rf "${CKA_WORK:?}/n06"; mkdir -p "$CKA_WORK/n06"
for a in shop blog; do
  kubectl -n n06 create deploy $a --image="$IMG_WHOAMI" >/dev/null
  kubectl -n n06 expose deploy $a --port=80 >/dev/null
done
ensure_client n06; ensure_curl n06
wait_deploy n06 shop; wait_deploy n06 blog
info "namespace n06 ready (IngressClass: traefik; controller svc: traefik.traefik:80/443)"
