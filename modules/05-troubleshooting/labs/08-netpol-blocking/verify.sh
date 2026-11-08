#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
conn() { kubectl -n t08 exec deploy/"$1" -- /agnhost connect "$2" --timeout=3s >/dev/null 2>&1; }
check_eq "default-deny unchanged" "$(kj -n t08 netpol default-deny '{.spec.podSelector}|{.spec.policyTypes}|{.spec.ingress}{.spec.egress}')" '{}|["Ingress","Egress"]|'
no_allow_all() { ! kubectl -n t08 get netpol -o jsonpath='{range .items[*]}{.spec.ingress}{.spec.egress}{"\n"}{end}' | grep -q '{}'; }
check "no allow-all rule (empty selector) in any policy" no_allow_all
check_retry "frontend -> backend:8080 works" 20 conn frontend backend:8080
check_retry "backend -> db:6379 works" 20 conn backend db:6379
check "frontend -> db:6379 still blocked" sh -c "! kubectl -n t08 exec deploy/frontend -- /agnhost connect db:6379 --timeout=3s"
verify_done
