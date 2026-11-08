#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns n01
rm -f "${CKA_ANS:?}"/n01-*
kubectl get svc -A -o jsonpath='{range .items[*]}{.spec.ports[*].nodePort}{"\n"}{end}' | grep -qw 30180 && warn "nodePort 30180 already used elsewhere"
kubectl -n n01 create deploy web --image="$IMG_AGNHOST" --replicas=3 --port=8080 -- /agnhost netexec --http-port=8080 >/dev/null
ensure_client n01
wait_deploy n01 web
info "namespace n01 ready: deployment web (agnhost, listens on 8080), pod client"
