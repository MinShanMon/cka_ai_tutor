#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
ok() { kubectl -n "$1" exec "$2" -- wget -q -O /dev/null -T 2 "$3" >/dev/null 2>&1; }
no() { ! ok "$@"; }
check_eq "default-deny-ingress selects all pods, Ingress only, no rules" "$(kj -n n04 netpol default-deny-ingress '{.spec.podSelector}|{.spec.policyTypes}|{.spec.ingress}')" '{}|["Ingress"]|'
check "allow-frontend-web exists" kubectl -n n04 get netpol allow-frontend-web
check "allow-api-internal exists" kubectl -n n04 get netpol allow-api-internal
check_retry "frontend -> web:80 allowed" 20 ok n04 frontend http://web
check "frontend -> api:8080 allowed" ok n04 frontend http://api:8080/hostname
check "other -> api:8080 allowed" ok n04 other http://api:8080/hostname
check "other -> web:80 blocked" no n04 other http://web
check "n04-ext/outsider -> web blocked" no n04-ext outsider http://web.n04
check "n04-ext/outsider -> api blocked" no n04-ext outsider http://api.n04:8080/hostname
verify_done
