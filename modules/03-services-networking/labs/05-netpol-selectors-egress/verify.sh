#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
ok() { kubectl -n "$1" exec "$2" -- /agnhost connect "$3" --timeout=3s >/dev/null 2>&1; }
no() { ! ok "$@"; }
check_eq "namespace n05-mon labelled team=monitoring" "$(kj ns n05-mon '{.metadata.labels.team}')" "monitoring"
check "backend-ingress exists" kubectl -n n05-app get netpol backend-ingress
check "backend-egress exists" kubectl -n n05-app get netpol backend-egress
check_retry "scraper (n05-mon) -> backend:8080 allowed" 20 ok n05-mon scraper backend.n05-app:8080
check "grafana (n05-mon, role=dashboard) -> backend blocked" no n05-mon grafana backend.n05-app:8080
check "intruder (n05-other, role=scraper) -> backend blocked" no n05-other intruder backend.n05-app:8080
check_retry "backend -> db.n05-data:5432 allowed (incl. DNS)" 20 ok n05-app backend db.n05-data:5432
check "backend -> web.n05-other:80 blocked" no n05-app backend web.n05-other:80
check "backend -> kubernetes API blocked" no n05-app backend kubernetes.default:443
verify_done
